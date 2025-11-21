# Anucoin

A simple fungible token smart contract written in [Clarity](https://docs.stacks.co/write-smart-contracts/clarity-language) and managed with [Clarinet](https://docs.hiro.so/clarinet/).

This project defines an **Anucoin** fungible token and provides helper functions for minting, transferring, and querying balances.

## Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/how-to-guides/how-to-set-up-local-development-environment) (v3.10.0 or newer)
- Node.js (optional, only needed if you later add JS/TS tests via the generated `package.json`)

You can verify your Clarinet installation with:

```bash path=null start=null
clarinet --version
```

## Project structure

- `Clarinet.toml` – Clarinet project manifest; registers the `anucoin` contract
- `contracts/anucoin.clar` – Anucoin fungible token smart contract
- `settings/` – (optional) network configuration files if you choose to add them later
- `tests/` – (optional) Clarinet tests (not yet added in this starter)

## The Anucoin contract

The contract lives at `contracts/anucoin.clar` and declares a fungible token named `anucoin`:

```clarity path=null start=null
(define-fungible-token anucoin)
```

### State

- `owner: (optional principal)` – account allowed to mint new tokens (if set)
- `total-supply: uint` – tracks the total amount of minted Anucoin

### Public and read-only functions

- `(get-owner)` → `(response (optional principal) uint)`  
  Returns the optional owner principal.

- `(get-total-supply)` → `(response uint uint)`  
  Returns the total supply of Anucoin that has been minted.

- `(get-balance who)` → `(response uint uint)`  
  Returns the token balance for `who` by calling `ft-get-balance`.

- `(set-owner new-owner)` → `(response principal uint)`  
  Sets the contract owner **once**. Subsequent calls fail with `ERR-OWNER-ALREADY-SET`.

- `(mint amount recipient)` → `(response uint uint)`  
  Mints `amount` of Anucoin to `recipient`. Only the current owner may call this.

- `(transfer amount recipient)` → `(response uint uint)`  
  Transfers `amount` from `tx-sender` to `recipient` using `ft-transfer?`.

### Error codes

- `u100` – owner already set
- `u101` – owner not set
- `u102` – unauthorized (caller is not the owner)
- `u103` – mint failed
- `u104` – transfer failed

## Typical flow in Clarinet console

1. **Start the Clarinet console**:

   ```bash path=null start=null
   clarinet console
   ```

2. **Set the contract owner** (run inside the console):

   ```clarity path=null start=null
   (contract-call? .anucoin set-owner tx-sender)
   ```

3. **Mint some Anucoin to an account**:

   ```clarity path=null start=null
   (contract-call? .anucoin mint u1000 tx-sender)
   ```

4. **Check your balance**:

   ```clarity path=null start=null
   (contract-call? .anucoin get-balance tx-sender)
   ```

5. **Transfer Anucoin to another principal**:

   ```clarity path=null start=null
   (contract-call? .anucoin transfer u100 'ST3J2GVMMM2R07ZFBJDWTYEYAR8FZH5WKDTFJ9AHA)
   ```

## Development commands

From the project root (`anucoin` directory):

### Check contracts

Run syntactic and basic semantic checks on all contracts registered in `Clarinet.toml`:

```bash path=null start=null
clarinet check
```

### Check a single file

You can also target a single contract file directly:

```bash path=null start=null
clarinet check contracts/anucoin.clar
```

## Next steps

- Add Clarinet tests under `tests/` that exercise minting, transferring, and access control.
- Configure `settings/Devnet.toml`/`Testnet.toml`/`Mainnet.toml` if you want to deploy beyond local testing.
- Integrate this contract with a frontend or backend that calls its public functions via a Stacks node.
