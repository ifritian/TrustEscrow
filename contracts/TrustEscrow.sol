// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts@5.0.2/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts@5.0.2/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts@5.0.2/utils/ReentrancyGuard.sol";
import {Ownable} from "@openzeppelin/contracts@5.0.2/access/Ownable.sol";

/// @dev The only two functions we need from the SPACE ID "Agent ID" contract.
interface IAgentID {
    function balanceOf(address owner) external view returns (uint256);
    function handleOf(address owner) external view returns (string memory);
}

/**
 * @title TrustEscrow
 * @notice Escrow between two Agent ID holders where the worker's security
 *         deposit shrinks as their on-chain reputation grows.
 *
 * Why Agent ID matters here:
 *  - Only addresses that hold an Agent ID can take part (one human = one ID,
 *    soulbound), so a bad actor cannot wipe a bad record by creating a new ID.
 *  - Reputation is attached to that address, so it cannot be bought or sold.
 *
 * Flow:
 *  1. Client creates an order and locks the payment.
 *  2. Worker accepts and locks a deposit (stake). The stake depends on the
 *     worker's reputation: 100% of the order for a newcomer, down to 10%.
 *  3. Worker submits a hash of the delivered work before the deadline.
 *  4. Client approves, or stays silent and anyone can release after the review
 *     period, or the client disputes and the arbiter decides.
 *  5. If the worker misses the deadline the client takes the payment back plus
 *     the worker's stake.
 *
 * Known limits (be honest about them in the submission):
 *  - Disputes are decided by an arbiter address set by the owner. If the arbiter
 *    stays silent, funds are returned to their owners after ARBITER_TIMEOUT.
 *  - "One human = one ID" is enforced by Binance, not by this contract.
 *  - The token must be a plain ERC20 (no fee-on-transfer).
 */
contract TrustEscrow is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    // ---------------------------------------------------------------------
    // Config
    // ---------------------------------------------------------------------
    IERC20 public immutable token;
    IAgentID public immutable agentId;
    /// @notice Orders below this amount do not build reputation (anti-farming).
    uint256 public immutable minRepAmount;
    address public arbiter;

    uint256 public constant START_STAKE_BPS = 10_000; // 100% for a newcomer
    uint256 public constant MIN_STAKE_BPS = 1_000; // never below 10%
    uint256 public constant STEP_BPS = 1_000; // each reputation level -10%
    uint256 public constant MAX_PAIR_CREDITS = 1; // same two people: only the first deal builds reputation
    uint256 public constant ARBITER_TIMEOUT = 7 days;
    uint64 public constant MIN_REVIEW = 1 days;
    uint64 public constant MAX_REVIEW = 14 days;

    // ---------------------------------------------------------------------
    // Data
    // ---------------------------------------------------------------------
    enum Status {
        None,
        Created, // payment locked, waiting for the worker
        Accepted, // worker locked the stake, work in progress
        Submitted, // delivery hash posted, client reviewing
        Disputed, // waiting for the arbiter
        Completed, // worker paid
        Failed, // client refunded + worker stake slashed
        Cancelled, // client cancelled before acceptance
        Split // arbiter silent: everyone got their own money back
    }

    struct Order {
        address client;
        address worker;
        Status status;
        uint256 amount;
        uint256 stake;
        uint64 deadline;
        uint64 reviewPeriod;
        uint64 reviewEnds;
        uint64 disputedAt;
        bytes32 deliveryHash;
    }

    struct Reputation {
        uint32 completed; // credited successful deals
        uint32 failed; // missed deadlines or lost disputes
        uint256 volume; // credited volume in token units
    }

    uint256 public orderCount;
    mapping(uint256 => Order) private _orders;
    mapping(address => Reputation) private _rep;
    mapping(bytes32 => uint8) public pairCredits;

    // ---------------------------------------------------------------------
    // Events
    // ---------------------------------------------------------------------
    event OrderCreated(
        uint256 indexed id,
        address indexed client,
        address indexed worker,
        string clientHandle,
        string workerHandle,
        uint256 amount,
        uint64 deadline
    );
    event OrderAccepted(uint256 indexed id, uint256 stake, uint256 stakeBps);
    event WorkSubmitted(uint256 indexed id, bytes32 deliveryHash, uint64 reviewEnds);
    event OrderApproved(uint256 indexed id);
    event OrderAutoReleased(uint256 indexed id);
    event OrderDisputed(uint256 indexed id);
    event DisputeResolved(uint256 indexed id, bool forWorker);
    event OrderRefunded(uint256 indexed id, uint256 stakeSlashed);
    event OrderCancelled(uint256 indexed id);
    event OrderSplit(uint256 indexed id);
    event ArbiterChanged(address indexed arbiter);
    event ReputationChanged(address indexed account, uint32 completed, uint32 failed, uint256 volume);

    // ---------------------------------------------------------------------
    // Errors
    // ---------------------------------------------------------------------
    error NoAgentID(address account);
    error SameParty();
    error BadParams();
    error WrongStatus(Status current);
    error NotAllowed();
    error TooLate();
    error TooEarly();
    error NoArbiter();

    constructor(address token_, address agentId_, address arbiter_, uint256 minRepAmount_) Ownable(msg.sender) {
        if (token_ == address(0) || agentId_ == address(0)) revert BadParams();
        token = IERC20(token_);
        agentId = IAgentID(agentId_);
        arbiter = arbiter_;
        minRepAmount = minRepAmount_;
        emit ArbiterChanged(arbiter_);
    }

    // ---------------------------------------------------------------------
    // Views
    // ---------------------------------------------------------------------
    function hasAgentId(address account) public view returns (bool) {
        return agentId.balanceOf(account) > 0;
    }

    function getOrder(uint256 id) external view returns (Order memory) {
        return _orders[id];
    }

    function reputationOf(address account)
        external
        view
        returns (uint32 completed, uint32 failed, uint256 volume, uint256 stakeBps)
    {
        Reputation memory r = _rep[account];
        return (r.completed, r.failed, r.volume, stakeBpsFor(account));
    }

    /// @notice Reputation level: successes minus double the failures (never below 0).
    function levelOf(address account) public view returns (uint256) {
        Reputation memory r = _rep[account];
        uint256 penalty = uint256(r.failed) * 2;
        return r.completed > penalty ? r.completed - penalty : 0;
    }

    /// @notice Share of the order amount a worker must lock as a deposit.
    function stakeBpsFor(address account) public view returns (uint256) {
        uint256 reduction = levelOf(account) * STEP_BPS;
        if (reduction >= START_STAKE_BPS - MIN_STAKE_BPS) return MIN_STAKE_BPS;
        return START_STAKE_BPS - reduction;
    }

    // ---------------------------------------------------------------------
    // Client / worker actions
    // ---------------------------------------------------------------------
    /// @notice Free action for any Agent ID holder: publish what you offer (link or short text).
    /// Costs only gas, stores nothing (event only), so anyone can use it to be discoverable.
    event ProfileSet(address indexed account, string uri);

    function setProfile(string calldata uri) external {
        if (!hasAgentId(msg.sender)) revert NoAgentID(msg.sender);
        if (bytes(uri).length == 0 || bytes(uri).length > 256) revert BadParams();
        emit ProfileSet(msg.sender, uri);
    }

    function createOrder(address worker, uint256 amount, uint64 deadline, uint64 reviewPeriod)
        external
        nonReentrant
        returns (uint256 id)
    {
        if (!hasAgentId(msg.sender)) revert NoAgentID(msg.sender);
        if (!hasAgentId(worker)) revert NoAgentID(worker);
        if (worker == msg.sender) revert SameParty();
        if (amount == 0 || deadline <= block.timestamp) revert BadParams();
        if (reviewPeriod < MIN_REVIEW || reviewPeriod > MAX_REVIEW) revert BadParams();

        id = ++orderCount;
        Order storage o = _orders[id];
        o.client = msg.sender;
        o.worker = worker;
        o.status = Status.Created;
        o.amount = amount;
        o.deadline = deadline;
        o.reviewPeriod = reviewPeriod;

        token.safeTransferFrom(msg.sender, address(this), amount);

        emit OrderCreated(
            id, msg.sender, worker, agentId.handleOf(msg.sender), agentId.handleOf(worker), amount, deadline
        );
    }

    function acceptOrder(uint256 id) external nonReentrant {
        Order storage o = _orders[id];
        if (o.status != Status.Created) revert WrongStatus(o.status);
        if (msg.sender != o.worker) revert NotAllowed();
        if (block.timestamp >= o.deadline) revert TooLate();
        if (!hasAgentId(msg.sender)) revert NoAgentID(msg.sender);

        uint256 bps = stakeBpsFor(msg.sender);
        uint256 stake = (o.amount * bps) / 10_000;

        o.status = Status.Accepted;
        o.stake = stake;
        if (stake > 0) token.safeTransferFrom(msg.sender, address(this), stake);

        emit OrderAccepted(id, stake, bps);
    }

    function cancelOrder(uint256 id) external nonReentrant {
        Order storage o = _orders[id];
        if (o.status != Status.Created) revert WrongStatus(o.status);
        if (msg.sender != o.client) revert NotAllowed();

        o.status = Status.Cancelled;
        token.safeTransfer(o.client, o.amount);
        emit OrderCancelled(id);
    }

    function submitWork(uint256 id, bytes32 deliveryHash) external {
        Order storage o = _orders[id];
        if (o.status != Status.Accepted) revert WrongStatus(o.status);
        if (msg.sender != o.worker) revert NotAllowed();
        if (block.timestamp > o.deadline) revert TooLate();
        if (deliveryHash == bytes32(0)) revert BadParams();

        o.status = Status.Submitted;
        o.deliveryHash = deliveryHash;
        o.reviewEnds = uint64(block.timestamp) + o.reviewPeriod;

        emit WorkSubmitted(id, deliveryHash, o.reviewEnds);
    }

    function approve(uint256 id) external nonReentrant {
        Order storage o = _orders[id];
        if (o.status != Status.Submitted) revert WrongStatus(o.status);
        if (msg.sender != o.client) revert NotAllowed();

        _payWorker(id, o, false);
        emit OrderApproved(id);
    }

    /// @notice If the client stays silent after the review period, anyone can pay the worker.
    function autoRelease(uint256 id) external nonReentrant {
        Order storage o = _orders[id];
        if (o.status != Status.Submitted) revert WrongStatus(o.status);
        if (block.timestamp <= o.reviewEnds) revert TooEarly();

        _payWorker(id, o, false);
        emit OrderAutoReleased(id);
    }

    function dispute(uint256 id) external {
        Order storage o = _orders[id];
        if (o.status != Status.Submitted) revert WrongStatus(o.status);
        if (msg.sender != o.client) revert NotAllowed();
        if (block.timestamp > o.reviewEnds) revert TooLate();
        if (arbiter == address(0)) revert NoArbiter();

        o.status = Status.Disputed;
        o.disputedAt = uint64(block.timestamp);
        emit OrderDisputed(id);
    }

    function resolve(uint256 id, bool forWorker) external nonReentrant {
        Order storage o = _orders[id];
        if (o.status != Status.Disputed) revert WrongStatus(o.status);
        if (msg.sender != arbiter) revert NotAllowed();

        if (forWorker) {
            _payWorker(id, o, true);
        } else {
            _slashWorker(id, o);
        }
        emit DisputeResolved(id, forWorker);
    }

    /// @notice Arbiter did not answer in time: each side gets its own money back, reputation unchanged.
    function splitAfterTimeout(uint256 id) external nonReentrant {
        Order storage o = _orders[id];
        if (o.status != Status.Disputed) revert WrongStatus(o.status);
        if (msg.sender != o.client && msg.sender != o.worker) revert NotAllowed();
        if (block.timestamp <= o.disputedAt + ARBITER_TIMEOUT) revert TooEarly();

        o.status = Status.Split;
        token.safeTransfer(o.client, o.amount);
        if (o.stake > 0) token.safeTransfer(o.worker, o.stake);
        emit OrderSplit(id);
    }

    /// @notice Worker accepted but missed the deadline: client takes payment and the stake.
    function claimRefund(uint256 id) external nonReentrant {
        Order storage o = _orders[id];
        if (o.status != Status.Accepted) revert WrongStatus(o.status);
        if (msg.sender != o.client) revert NotAllowed();
        if (block.timestamp <= o.deadline) revert TooEarly();

        _slashWorker(id, o);
    }

    // ---------------------------------------------------------------------
    // Admin
    // ---------------------------------------------------------------------
    function setArbiter(address newArbiter) external onlyOwner {
        arbiter = newArbiter;
        emit ArbiterChanged(newArbiter);
    }

    // ---------------------------------------------------------------------
    // Internal
    // ---------------------------------------------------------------------
    function _payWorker(uint256, Order storage o, bool clientAtFault) internal {
        o.status = Status.Completed;
        token.safeTransfer(o.worker, o.amount + o.stake);
        _credit(o.client, o.worker, o.amount, clientAtFault);
    }

    function _slashWorker(uint256 id, Order storage o) internal {
        o.status = Status.Failed;
        token.safeTransfer(o.client, o.amount + o.stake);
        Reputation storage r = _rep[o.worker];
        r.failed += 1;
        emit OrderRefunded(id, o.stake);
        emit ReputationChanged(o.worker, r.completed, r.failed, r.volume);
    }

    function _credit(address client, address worker, uint256 amount, bool clientAtFault) internal {
        if (amount >= minRepAmount) {
            bytes32 key = _pairKey(client, worker);
            if (pairCredits[key] < MAX_PAIR_CREDITS) {
                pairCredits[key] += 1;
                Reputation storage w = _rep[worker];
                w.completed += 1;
                w.volume += amount;
                emit ReputationChanged(worker, w.completed, w.failed, w.volume);
                if (!clientAtFault) {
                    Reputation storage c = _rep[client];
                    c.completed += 1;
                    c.volume += amount;
                    emit ReputationChanged(client, c.completed, c.failed, c.volume);
                }
            }
        }
        if (clientAtFault) {
            Reputation storage cf = _rep[client];
            cf.failed += 1;
            emit ReputationChanged(client, cf.completed, cf.failed, cf.volume);
        }
    }

    function _pairKey(address a, address b) internal pure returns (bytes32) {
        return a < b ? keccak256(abi.encode(a, b)) : keccak256(abi.encode(b, a));
    }
}
