# SimpleVault — staked on Verdikta Verifiers (testnet)

A minimal ETH vault for the Verdikta #403 walkthrough (maker run).

## Intended behaviour

- `deposit()` credits `balances[msg.sender]` with the ETH sent.
- `withdraw()` pays the caller their full recorded balance, exactly once.
- **Invariant:** a withdrawal must reduce the caller's recorded balance to zero
  BEFORE any ETH is sent (checks-effects-interactions). One deposit can never
  be withdrawn more than once.

## Known finding (the staked bug, HIGH)

`withdraw()` sends ETH with a low-level `call` BEFORE setting
`balances[msg.sender] = 0`. A caller contract whose `receive()` re-enters
`withdraw()` is paid again on every re-entry and drains the vault.
Proof: `forge test --match-test testReentrancyDrainsVault` — the attacker
deposits 1 ether and ends with the vault's whole 10 ether.

## Scope for the listing

- In scope: `src/Vault.sol` (the `withdraw()` flow).
- Out of scope: `test/` (proof only), `README.md`, `.verdikta/`.

## Run

```
forge build
forge test
```
