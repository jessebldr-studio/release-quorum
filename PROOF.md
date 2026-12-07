# Onyx deployment proof

Release Quorum and Rollout Desk are active on Gno.land Onyx, chain `onyx-1`. The node reported `v1.8.1-rc.1`. The CLI used the matching `v1.8.1` source commit.

- [Project and all three release states](https://onyx.testnets.gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/releasequorum:g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/weather-widget)
- [Ready receipt](https://onyx.testnets.gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/releasequorum:g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/weather-widget/v1.4.2)
- [Revoked receipt](https://onyx.testnets.gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/releasequorum:g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/weather-widget/v1.4.1)
- [Rollout Desk](https://onyx.testnets.gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/rollout)
- [Screen demo](demo/release-quorum.mp4) and captures of the [ready release](demo/ready.png), [revoked release](demo/revoked.png), and [blocked rollout](demo/blocked.png)

## Signed transactions

The three transaction signers are testnet keys for the maintainer and two reviewers. The project's third reviewer abstained.

| Action | Block | Transaction hash |
| --- | ---: | --- |
| Deploy Release Quorum | 1670196 | `4890c1ba65bf4b9c520b29022278fe58d58f39e2b7d8823115106ddf23ae2d68` |
| Deploy Rollout Desk | 1670223 | `2d75b29b0e16ba998f5bb72909fb0bd021e5a0c2baeca5e5238ac4120fb1d012` |
| Register weather-widget with a two-of-three quorum | 1670234 | `c3a36953e1580329690c60cb90ffcd29c25d459ba8c5c5c8e38a82cba6cd0a2d` |
| Propose v1.4.1 | 1670235 | `8bb870d87f8d8f657c501312fe811c5d54d1c8a3cb2c43f63add5dec3a85129c` |
| First reviewer approves v1.4.1 | 1670252 | `242e87f80b36cccc55699dae247a34f6f165619b1b6af1692ed7931a9fd87e5e` |
| Second reviewer approves v1.4.1 | 1670253 | `20cb01c0c55b32dba6702cbc6d196863ac0f7b6796bdbdf56c683b6ba212ecaf` |
| Record the rollout in the consumer realm | 1670255 | `60a5b82bbf6fff86c51ab832842905a362110c125324ce1824e16e8e041c55d9` |
| First reviewer withdraws approval | 1670256 | `6f81b600c1878a5f97495dcd17d3b385b68d50e6411c8a646b0d4469fcedc917` |
| First reviewer approves again | 1670257 | `802f209bd313674b395aff3d3200e23221ee201e9f0f59f52f72a2a3ebfcad76` |
| Maintainer revokes v1.4.1 | 1670258 | `8e78d8d9631ecf4668f6817be96d3ad15973ec5669eaa84a6e00a2ccedcbf423` |
| Propose v1.4.2 | 1670260 | `380c4a33c463475583792ef687ac052dea30765adc13a3ab8ba151d708a5976a` |
| First reviewer approves v1.4.2 | 1670261 | `99fd8eecfdbfe351e4094e1112b640e2328395b552cc82dbd423a63468443636` |
| Second reviewer approves v1.4.2 | 1670262 | `1ba083b775fb72bc8202792b189eb81b9c83f8ef3076e1d81ae1c086d6e12f29` |
| Propose v1.4.3 | 1670263 | `6119b3c26ee33ec72ccbb22240bace7981acbcd4338931c26b0a25ff1334efc5` |

The Rollout Desk rendered **Cleared now** at quorum. After a reviewer withdrew, it rendered **Blocked now** and retained the recorded block number. The reviewer restored quorum with a new transaction. The maintainer's revocation blocked rollout again. The v1.4.2 receipt has signatures for its own fingerprint. The v1.4.3 receipt awaits its first approval.

Four Onyx simulations refused to record a release below quorum, record from a different wallet, record a mismatched artifact, and approve a revoked version. The node returned the associated guard message for each attempt.

## Reproduce a read

Query the recorded rollout transaction at the [Onyx RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x60a5b82bbf6fff86c51ab832842905a362110c125324ce1824e16e8e041c55d9).

To reproduce the v1.4.2 demo artifact fingerprint, run

```sh
printf '%s\n' 'weather-widget release v1.4.2' | sha256sum
```

Compare the result with the fingerprint on the [v1.4.2 receipt](https://onyx.testnets.gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/releasequorum:g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/weather-widget/v1.4.2).
