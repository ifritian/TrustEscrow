# TrustEscrow

Escrow on BNB Chain between two **Agent ID** holders, where the worker's security deposit shrinks as their on-chain record grows.

Built for the Binance / BNB Chain Agent ID Hackathon.

- **Live site (read-only partner check):** https://trustescrow.ifritiana.workers.dev
- **Contract (BNB Smart Chain mainnet):** [`0x53C15Ae8d044f25efeEc1b010779F85243eF66ee`](https://bscscan.com/address/0x53C15Ae8d044f25efeEc1b010779F85243eF66ee#code), source verified on BscScan
- **X:** [@TrustEscrowBNB](https://x.com/TrustEscrowBNB)
- **Demo video (1 min):** https://youtu.be/7bHI1y7T2m4

## The problem

You hire someone you have never met. Pay first and they might vanish. Work first and you might not get paid. A plain escrow only holds the payment: the worker can still take the job and walk away, and a newcomer looks the same as a veteran.

## The idea

1. The **client locks the payment** in the contract.
2. The **worker accepts and locks a deposit**. The deposit depends on their record: 100% of the deal for a newcomer, falling by 10 percentage points per level down to 10%.
3. The worker delivers and posts a hash of the work.
4. The client approves, or stays silent and the payment is released automatically after the review period (1 to 14 days).
5. If the client disputes, an arbiter decides. The loser loses their deposit and takes a mark on their record.

Reputation level is `completed − 2 × failed`, so one failure cancels two successes: a good record is earned slowly and lost quickly.

## Where Agent ID is used

- **Entry ticket.** `createOrder` requires both client and worker to hold an Agent ID, and `acceptOrder` checks the worker again.
- **Names in the record.** `OrderCreated` stores both Agent ID handles, so history reads as names, not anonymous addresses.
- **Reputation hangs on the Agent ID wallet.** Completed and failed deals are counted per address, and that count sets the next deposit.
- **Free profile.** `setProfile(string uri)` lets an Agent ID holder publish what they offer. It is event-only, costs no deposit and is rejected for wallets without an Agent ID.

Agent ID contract used: `0x60B9262456dE011F7d15a54CdD8c48bAaa8B022F` (`balanceOf`, `handleOf`).

## Proof of use on mainnet

The first real call from an Agent ID holder: `treasury001.ai` called `setProfile` on the mainnet contract from a Binance Agentic Wallet (success, block 137046571, 2 Dec 2026).
[View the transaction on BscScan](https://bscscan.com/tx/0x93bd61c5bcf987384ad1f92d70312d26686f981f84bdd9c88cc3960745d07fe5)

## Anti-farming

- Repeat deals between the same two wallets count once (`MAX_PAIR_CREDITS = 1`).
- Deals below `minRepAmount` (10 USDT) build no record.

## Contract parameters

| | |
|---|---|
| Payment token | USDT on BNB Chain, `0x55d398326f99059fF775485246999027B3197955` |
| Deposit range | 100% down to 10%, in steps of 10% |
| Review period | 1 to 14 days |
| Arbiter timeout | 7 days (funds return to their owners if the arbiter stays silent) |
| Compiler | Solidity 0.8.24, EVM paris, optimizer 200 runs |
| Dependencies | OpenZeppelin Contracts 5.0.2 (Ownable, ReentrancyGuard, SafeERC20) |

## Honest limits

- **One arbiter decides disputes.** It is a single address set at deployment, which the owner can replace, so it is a point of trust.
- **One person, one Agent ID is Binance's rule.** The contract cannot check it. Someone holding several Agent IDs could still build a record between their own wallets, although repeat deals and deals under the minimum do not count.
- **The token must be a plain ERC20** (no fee-on-transfer).
- **The website only reads.** An Agent ID lives in an Agentic Wallet, which today can call this contract only through an agent with Developer Mode on. Binance warns about that mode, so the site never asks anyone to enable it.
- The contract has not had an independent security audit.

## Repository layout

```
contracts/TrustEscrow.sol            the escrow contract (MIT)
contracts/TrustEscrow.flattened.sol   the same contract with OpenZeppelin inlined, as verified on BscScan
site/                                 static read-only partner check (HTML, CSS, JS)
```

The site reads the mainnet contract through public BSC RPC endpoints using `ethers` v6 (bundled in `site/vendor`). It has no backend and never asks for a wallet connection or a signature. To run it locally, serve the `site/` folder with any static server.

## Owner permissions

The owner can replace the arbiter (`setArbiter`), hand over ownership (`transferOwnership`) or give it up (`renounceOwnership`). There is no pause, no fee, no minting and no way for the owner to take user funds out.

## Checking a partner

Paste a wallet address into the site. You get the number of finished and failed deals, and the deposit that wallet would owe on a new deal. Nothing to sign, no wallet connection.

## License

MIT, see [LICENSE](LICENSE). Bundled third-party files in `site/vendor` keep their own licenses: ethers.js (MIT), Bricolage Grotesque and Anton (SIL Open Font License).
