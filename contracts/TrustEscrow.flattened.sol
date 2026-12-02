// File: @openzeppelin/contracts@5.0.2/token/ERC20/IERC20.sol


// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/IERC20.sol)

pragma solidity ^0.8.20;

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(address account) external view returns (uint256);

    /**
     * @dev Moves a `value` amount of tokens from the caller's account to `to`.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(address to, uint256 value) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `owner` through {transferFrom}. This is
     * zero by default.
     *
     * This value changes when {approve} or {transferFrom} are called.
     */
    function allowance(address owner, address spender) external view returns (uint256);

    /**
     * @dev Sets a `value` amount of tokens as the allowance of `spender` over the
     * caller's tokens.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired value afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(address spender, uint256 value) external returns (bool);

    /**
     * @dev Moves a `value` amount of tokens from `from` to `to` using the
     * allowance mechanism. `value` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

// File: @openzeppelin/contracts@5.0.2/token/ERC20/extensions/IERC20Permit.sol


// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/extensions/IERC20Permit.sol)

pragma solidity ^0.8.20;

/**
 * @dev Interface of the ERC20 Permit extension allowing approvals to be made via signatures, as defined in
 * https://eips.ethereum.org/EIPS/eip-2612[EIP-2612].
 *
 * Adds the {permit} method, which can be used to change an account's ERC20 allowance (see {IERC20-allowance}) by
 * presenting a message signed by the account. By not relying on {IERC20-approve}, the token holder account doesn't
 * need to send a transaction, and thus is not required to hold Ether at all.
 *
 * ==== Security Considerations
 *
 * There are two important considerations concerning the use of `permit`. The first is that a valid permit signature
 * expresses an allowance, and it should not be assumed to convey additional meaning. In particular, it should not be
 * considered as an intention to spend the allowance in any specific way. The second is that because permits have
 * built-in replay protection and can be submitted by anyone, they can be frontrun. A protocol that uses permits should
 * take this into consideration and allow a `permit` call to fail. Combining these two aspects, a pattern that may be
 * generally recommended is:
 *
 * ```solidity
 * function doThingWithPermit(..., uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) public {
 *     try token.permit(msg.sender, address(this), value, deadline, v, r, s) {} catch {}
 *     doThing(..., value);
 * }
 *
 * function doThing(..., uint256 value) public {
 *     token.safeTransferFrom(msg.sender, address(this), value);
 *     ...
 * }
 * ```
 *
 * Observe that: 1) `msg.sender` is used as the owner, leaving no ambiguity as to the signer intent, and 2) the use of
 * `try/catch` allows the permit to fail and makes the code tolerant to frontrunning. (See also
 * {SafeERC20-safeTransferFrom}).
 *
 * Additionally, note that smart contract wallets (such as Argent or Safe) are not able to produce permit signatures, so
 * contracts should have entry points that don't rely on permit.
 */
interface IERC20Permit {
    /**
     * @dev Sets `value` as the allowance of `spender` over ``owner``'s tokens,
     * given ``owner``'s signed approval.
     *
     * IMPORTANT: The same issues {IERC20-approve} has related to transaction
     * ordering also apply here.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero address.
     * - `deadline` must be a timestamp in the future.
     * - `v`, `r` and `s` must be a valid `secp256k1` signature from `owner`
     * over the EIP712-formatted function arguments.
     * - the signature must use ``owner``'s current nonce (see {nonces}).
     *
     * For more information on the signature format, see the
     * https://eips.ethereum.org/EIPS/eip-2612#specification[relevant EIP
     * section].
     *
     * CAUTION: See Security Considerations above.
     */
    function permit(
        address owner,
        address spender,
        uint256 value,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external;

    /**
     * @dev Returns the current nonce for `owner`. This value must be
     * included whenever a signature is generated for {permit}.
     *
     * Every successful call to {permit} increases ``owner``'s nonce by one. This
     * prevents a signature from being used multiple times.
     */
    function nonces(address owner) external view returns (uint256);

    /**
     * @dev Returns the domain separator used in the encoding of the signature for {permit}, as defined by {EIP712}.
     */
    // solhint-disable-next-line func-name-mixedcase
    function DOMAIN_SEPARATOR() external view returns (bytes32);
}

// File: @openzeppelin/contracts@5.0.2/utils/Address.sol


// OpenZeppelin Contracts (last updated v5.0.0) (utils/Address.sol)

pragma solidity ^0.8.20;

/**
 * @dev Collection of functions related to the address type
 */
library Address {
    /**
     * @dev The ETH balance of the account is not enough to perform the operation.
     */
    error AddressInsufficientBalance(address account);

    /**
     * @dev There's no code at `target` (it is not a contract).
     */
    error AddressEmptyCode(address target);

    /**
     * @dev A call to an address target failed. The target may have reverted.
     */
    error FailedInnerCall();

    /**
     * @dev Replacement for Solidity's `transfer`: sends `amount` wei to
     * `recipient`, forwarding all available gas and reverting on errors.
     *
     * https://eips.ethereum.org/EIPS/eip-1884[EIP1884] increases the gas cost
     * of certain opcodes, possibly making contracts go over the 2300 gas limit
     * imposed by `transfer`, making them unable to receive funds via
     * `transfer`. {sendValue} removes this limitation.
     *
     * https://consensys.net/diligence/blog/2019/09/stop-using-soliditys-transfer-now/[Learn more].
     *
     * IMPORTANT: because control is transferred to `recipient`, care must be
     * taken to not create reentrancy vulnerabilities. Consider using
     * {ReentrancyGuard} or the
     * https://solidity.readthedocs.io/en/v0.8.20/security-considerations.html#use-the-checks-effects-interactions-pattern[checks-effects-interactions pattern].
     */
    function sendValue(address payable recipient, uint256 amount) internal {
        if (address(this).balance < amount) {
            revert AddressInsufficientBalance(address(this));
        }

        (bool success, ) = recipient.call{value: amount}("");
        if (!success) {
            revert FailedInnerCall();
        }
    }

    /**
     * @dev Performs a Solidity function call using a low level `call`. A
     * plain `call` is an unsafe replacement for a function call: use this
     * function instead.
     *
     * If `target` reverts with a revert reason or custom error, it is bubbled
     * up by this function (like regular Solidity function calls). However, if
     * the call reverted with no returned reason, this function reverts with a
     * {FailedInnerCall} error.
     *
     * Returns the raw returned data. To convert to the expected return value,
     * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
     *
     * Requirements:
     *
     * - `target` must be a contract.
     * - calling `target` with `data` must not revert.
     */
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
     * but also transferring `value` wei to `target`.
     *
     * Requirements:
     *
     * - the calling contract must have an ETH balance of at least `value`.
     * - the called Solidity function must be `payable`.
     */
    function functionCallWithValue(address target, bytes memory data, uint256 value) internal returns (bytes memory) {
        if (address(this).balance < value) {
            revert AddressInsufficientBalance(address(this));
        }
        (bool success, bytes memory returndata) = target.call{value: value}(data);
        return verifyCallResultFromTarget(target, success, returndata);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
     * but performing a static call.
     */
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        (bool success, bytes memory returndata) = target.staticcall(data);
        return verifyCallResultFromTarget(target, success, returndata);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
     * but performing a delegate call.
     */
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        (bool success, bytes memory returndata) = target.delegatecall(data);
        return verifyCallResultFromTarget(target, success, returndata);
    }

    /**
     * @dev Tool to verify that a low level call to smart-contract was successful, and reverts if the target
     * was not a contract or bubbling up the revert reason (falling back to {FailedInnerCall}) in case of an
     * unsuccessful call.
     */
    function verifyCallResultFromTarget(
        address target,
        bool success,
        bytes memory returndata
    ) internal view returns (bytes memory) {
        if (!success) {
            _revert(returndata);
        } else {
            // only check if target is a contract if the call was successful and the return data is empty
            // otherwise we already know that it was a contract
            if (returndata.length == 0 && target.code.length == 0) {
                revert AddressEmptyCode(target);
            }
            return returndata;
        }
    }

    /**
     * @dev Tool to verify that a low level call was successful, and reverts if it wasn't, either by bubbling the
     * revert reason or with a default {FailedInnerCall} error.
     */
    function verifyCallResult(bool success, bytes memory returndata) internal pure returns (bytes memory) {
        if (!success) {
            _revert(returndata);
        } else {
            return returndata;
        }
    }

    /**
     * @dev Reverts with returndata if present. Otherwise reverts with {FailedInnerCall}.
     */
    function _revert(bytes memory returndata) private pure {
        // Look for revert reason and bubble it up if present
        if (returndata.length > 0) {
            // The easiest way to bubble the revert reason is using memory via assembly
            /// @solidity memory-safe-assembly
            assembly {
                let returndata_size := mload(returndata)
                revert(add(32, returndata), returndata_size)
            }
        } else {
            revert FailedInnerCall();
        }
    }
}

// File: @openzeppelin/contracts@5.0.2/token/ERC20/utils/SafeERC20.sol


// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/utils/SafeERC20.sol)

pragma solidity ^0.8.20;




/**
 * @title SafeERC20
 * @dev Wrappers around ERC20 operations that throw on failure (when the token
 * contract returns false). Tokens that return no value (and instead revert or
 * throw on failure) are also supported, non-reverting calls are assumed to be
 * successful.
 * To use this library you can add a `using SafeERC20 for IERC20;` statement to your contract,
 * which allows you to call the safe operations as `token.safeTransfer(...)`, etc.
 */
library SafeERC20 {
    using Address for address;

    /**
     * @dev An operation with an ERC20 token failed.
     */
    error SafeERC20FailedOperation(address token);

    /**
     * @dev Indicates a failed `decreaseAllowance` request.
     */
    error SafeERC20FailedDecreaseAllowance(address spender, uint256 currentAllowance, uint256 requestedDecrease);

    /**
     * @dev Transfer `value` amount of `token` from the calling contract to `to`. If `token` returns no value,
     * non-reverting calls are assumed to be successful.
     */
    function safeTransfer(IERC20 token, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeCall(token.transfer, (to, value)));
    }

    /**
     * @dev Transfer `value` amount of `token` from `from` to `to`, spending the approval given by `from` to the
     * calling contract. If `token` returns no value, non-reverting calls are assumed to be successful.
     */
    function safeTransferFrom(IERC20 token, address from, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeCall(token.transferFrom, (from, to, value)));
    }

    /**
     * @dev Increase the calling contract's allowance toward `spender` by `value`. If `token` returns no value,
     * non-reverting calls are assumed to be successful.
     */
    function safeIncreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 oldAllowance = token.allowance(address(this), spender);
        forceApprove(token, spender, oldAllowance + value);
    }

    /**
     * @dev Decrease the calling contract's allowance toward `spender` by `requestedDecrease`. If `token` returns no
     * value, non-reverting calls are assumed to be successful.
     */
    function safeDecreaseAllowance(IERC20 token, address spender, uint256 requestedDecrease) internal {
        unchecked {
            uint256 currentAllowance = token.allowance(address(this), spender);
            if (currentAllowance < requestedDecrease) {
                revert SafeERC20FailedDecreaseAllowance(spender, currentAllowance, requestedDecrease);
            }
            forceApprove(token, spender, currentAllowance - requestedDecrease);
        }
    }

    /**
     * @dev Set the calling contract's allowance toward `spender` to `value`. If `token` returns no value,
     * non-reverting calls are assumed to be successful. Meant to be used with tokens that require the approval
     * to be set to zero before setting it to a non-zero value, such as USDT.
     */
    function forceApprove(IERC20 token, address spender, uint256 value) internal {
        bytes memory approvalCall = abi.encodeCall(token.approve, (spender, value));

        if (!_callOptionalReturnBool(token, approvalCall)) {
            _callOptionalReturn(token, abi.encodeCall(token.approve, (spender, 0)));
            _callOptionalReturn(token, approvalCall);
        }
    }

    /**
     * @dev Imitates a Solidity high-level call (i.e. a regular function call to a contract), relaxing the requirement
     * on the return value: the return value is optional (but if data is returned, it must not be false).
     * @param token The token targeted by the call.
     * @param data The call data (encoded using abi.encode or one of its variants).
     */
    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        // We need to perform a low level call here, to bypass Solidity's return data size checking mechanism, since
        // we're implementing it ourselves. We use {Address-functionCall} to perform this call, which verifies that
        // the target address contains contract code and also asserts for success in the low-level call.

        bytes memory returndata = address(token).functionCall(data);
        if (returndata.length != 0 && !abi.decode(returndata, (bool))) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Imitates a Solidity high-level call (i.e. a regular function call to a contract), relaxing the requirement
     * on the return value: the return value is optional (but if data is returned, it must not be false).
     * @param token The token targeted by the call.
     * @param data The call data (encoded using abi.encode or one of its variants).
     *
     * This is a variant of {_callOptionalReturn} that silents catches all reverts and returns a bool instead.
     */
    function _callOptionalReturnBool(IERC20 token, bytes memory data) private returns (bool) {
        // We need to perform a low level call here, to bypass Solidity's return data size checking mechanism, since
        // we're implementing it ourselves. We cannot use {Address-functionCall} here since this should return false
        // and not revert is the subcall reverts.

        (bool success, bytes memory returndata) = address(token).call(data);
        return success && (returndata.length == 0 || abi.decode(returndata, (bool))) && address(token).code.length > 0;
    }
}

// File: @openzeppelin/contracts@5.0.2/utils/ReentrancyGuard.sol


// OpenZeppelin Contracts (last updated v5.0.0) (utils/ReentrancyGuard.sol)

pragma solidity ^0.8.20;

/**
 * @dev Contract module that helps prevent reentrant calls to a function.
 *
 * Inheriting from `ReentrancyGuard` will make the {nonReentrant} modifier
 * available, which can be applied to functions to make sure there are no nested
 * (reentrant) calls to them.
 *
 * Note that because there is a single `nonReentrant` guard, functions marked as
 * `nonReentrant` may not call one another. This can be worked around by making
 * those functions `private`, and then adding `external` `nonReentrant` entry
 * points to them.
 *
 * TIP: If you would like to learn more about reentrancy and alternative ways
 * to protect against it, check out our blog post
 * https://blog.openzeppelin.com/reentrancy-after-istanbul/[Reentrancy After Istanbul].
 */
abstract contract ReentrancyGuard {
    // Booleans are more expensive than uint256 or any type that takes up a full
    // word because each write operation emits an extra SLOAD to first read the
    // slot's contents, replace the bits taken up by the boolean, and then write
    // back. This is the compiler's defense against contract upgrades and
    // pointer aliasing, and it cannot be disabled.

    // The values being non-zero value makes deployment a bit more expensive,
    // but in exchange the refund on every call to nonReentrant will be lower in
    // amount. Since refunds are capped to a percentage of the total
    // transaction's gas, it is best to keep them low in cases like this one, to
    // increase the likelihood of the full refund coming into effect.
    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;

    uint256 private _status;

    /**
     * @dev Unauthorized reentrant call.
     */
    error ReentrancyGuardReentrantCall();

    constructor() {
        _status = NOT_ENTERED;
    }

    /**
     * @dev Prevents a contract from calling itself, directly or indirectly.
     * Calling a `nonReentrant` function from another `nonReentrant`
     * function is not supported. It is possible to prevent this from happening
     * by making the `nonReentrant` function external, and making it call a
     * `private` function that does the actual work.
     */
    modifier nonReentrant() {
        _nonReentrantBefore();
        _;
        _nonReentrantAfter();
    }

    function _nonReentrantBefore() private {
        // On the first call to nonReentrant, _status will be NOT_ENTERED
        if (_status == ENTERED) {
            revert ReentrancyGuardReentrantCall();
        }

        // Any calls to nonReentrant after this point will fail
        _status = ENTERED;
    }

    function _nonReentrantAfter() private {
        // By storing the original value once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _status = NOT_ENTERED;
    }

    /**
     * @dev Returns true if the reentrancy guard is currently set to "entered", which indicates there is a
     * `nonReentrant` function in the call stack.
     */
    function _reentrancyGuardEntered() internal view returns (bool) {
        return _status == ENTERED;
    }
}

// File: @openzeppelin/contracts@5.0.2/utils/Context.sol


// OpenZeppelin Contracts (last updated v5.0.1) (utils/Context.sol)

pragma solidity ^0.8.20;

/**
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }

    function _contextSuffixLength() internal view virtual returns (uint256) {
        return 0;
    }
}

// File: @openzeppelin/contracts@5.0.2/access/Ownable.sol


// OpenZeppelin Contracts (last updated v5.0.0) (access/Ownable.sol)

pragma solidity ^0.8.20;


/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * The initial owner is set to the address provided by the deployer. This can
 * later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
abstract contract Ownable is Context {
    address private _owner;

    /**
     * @dev The caller account is not authorized to perform an operation.
     */
    error OwnableUnauthorizedAccount(address account);

    /**
     * @dev The owner is not a valid owner account. (eg. `address(0)`)
     */
    error OwnableInvalidOwner(address owner);

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /**
     * @dev Initializes the contract setting the address provided by the deployer as the initial owner.
     */
    constructor(address initialOwner) {
        if (initialOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(initialOwner);
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        _checkOwner();
        _;
    }

    /**
     * @dev Returns the address of the current owner.
     */
    function owner() public view virtual returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if the sender is not the owner.
     */
    function _checkOwner() internal view virtual {
        if (owner() != _msgSender()) {
            revert OwnableUnauthorizedAccount(_msgSender());
        }
    }

    /**
     * @dev Leaves the contract without owner. It will not be possible to call
     * `onlyOwner` functions. Can only be called by the current owner.
     *
     * NOTE: Renouncing ownership will leave the contract without an owner,
     * thereby disabling any functionality that is only available to the owner.
     */
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        if (newOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(newOwner);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Internal function without access restriction.
     */
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

// File: TrustEscrow.sol


pragma solidity ^0.8.20;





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