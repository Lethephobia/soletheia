# Asset minter

Run these examples from the asset-minter workspace with a funded development keypair.
Set `PAYER` to its JSON file and `RECIPIENT` to a wallet address. The default RPC is Devnet.
Use `--rpc-url` to select another cluster. Each invocation issues one asset.

## NFTs

```sh
cargo run -- nft --payer "$PAYER" --recipient "$RECIPIENT" --collection-name "First Light" core
cargo run -- nft --payer "$PAYER" --recipient "$RECIPIENT" --collection "$COLLECTION" bubblegum-v2 --tree "$TREE"
```

The first command creates a collection. Use the printed collection address as
`COLLECTION` for subsequent members. Supplying the same name again creates a new
collection. Omit both options for a standalone NFT.

| Subcommand | Collection |
| --- | --- |
| `token-metadata`, `programmable` | Token Metadata collection NFT held by the payer. Membership is verified during issuance. |
| `core`, `bubblegum-v2` | MPL Core collection. New collections include the Bubblegum V2 plugin. Compressed NFTs require an existing V2 tree that allows the payer to mint. |
| `token-2022` | Standalone mint using the TokenMetadata extension. This path rejects Metaplex collection options. |

The metadata inscription contains a generated name with a number, symbol, description,
PNG reference, files, and traits for motif, palette, rarity and level. Numbers can repeat.
Metaplex fixtures use a 250 bps royalty with the payer as the sole creator.
A wallet needs an indexer that returns collection metadata to show the collection name.

## Fungible Token-2022 mints

```sh
cargo run -- fungible --payer "$PAYER" --recipient "$RECIPIENT" --decimals 6 --amount 1000 \
  --extensions transfer-fee,interest-bearing,pausable,mint-close-authority,default-account-state
cargo run -- fungible --payer "$PAYER" --recipient "$RECIPIENT" --decimals 6 --amount 1000 \
  --extensions scaled-ui-amount,non-transferable
```

All mints include MetadataPointer and TokenMetadata. Extra extensions are opt-in.
The amount is converted to base units before interest or UI scaling. The payer holds
the configured extension authorities.

| Extension | Fixture setting |
| --- | --- |
| `transfer-fee` | 25 bps, capped at 1,000,000 base units |
| `interest-bearing` | 350 bps |
| `scaled-ui-amount` | 1.5× multiplier |
| `pausable` | Initially unpaused |
| `mint-close-authority` | Payer |
| `default-account-state` | Initialized |
| `non-transferable` | Transfers disabled |
| `permanent-delegate` | The payer may transfer or burn tokens held by other accounts |

Duplicate extensions and combining `scaled-ui-amount` with `interest-bearing` are rejected.

## Transactions and tests

Collection creation is separate from member issuance. If a combined mint and
inscription exceed the legacy transaction size limit, the tool simulates issuance,
confirms the inscription, then submits the mint. A failed or unconfirmed mint may
leave a paid inscription or collection. Check the reported addresses and signatures
before retrying. Reuse an existing collection with `--collection`.

Run `cargo test --workspace` for offline tests. The ignored integration tests use an
isolated local validator with a faucet, initialized Inscription shards, Token Metadata,
Core, Bubblegum V2, MPL Account Compression and MPL Noop. They create temporary
keypairs and only connect to localhost.

```sh
ASSET_MINTER_TEST_RPC_PORT=8899 cargo test -p asset-minter-infrastructure --tests -- --ignored --test-threads=1
```
