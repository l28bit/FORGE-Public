# Local artifact inventory

Date: 2026-12-31  
Binary packages are gitignored and are not stored in Git. Restore them by rebuilding from the recorded source revision.

## Previously qualified FINALITY artifacts

Source commit: `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`  
Local evidence: `qualification/results/SHA256SUMS`  
Signing fingerprint: `BF10 B7B5 2506 5D8A FA20  CD6D C209 21DB F437 A61C`

```
add2c8c0885c51e3b198b7d174127e4c187876cc472f654c6c60e69efa31b113  forge-ref_1.0.0-1_all.deb
adab342f2199398b2526cad6373bd240113df60753cc722a679aa912879c12eb  forge-ref_1.1.0-1_all.deb
1c34a010adac148d7176dc30d4cff7327678ceefde2ad84ddd105897d140bb37  forge-ref-1.0.0-1.noarch.rpm
f7573fccc0b923810ff056c751910df007d75118884f8a95714b12df066201db  forge-ref-1.0.0-1.src.rpm
948db0a2b8d8ed6e156c119515dbd89bbdf366d49418b15019f8592c5e7932c8  forge-ref-1.1.0-1.noarch.rpm
8576d2294477b8476fc22895661a9d57ff6a0cf87cb469cbedc737ec81993a3a  forge-ref-1.1.0-1.src.rpm
64141c93a3f89fdec51d395bd7f09b7e23af9e48419cc8d3fb7da69b2b076285  forge-ref-1.0.0.tar.gz
dc60e65f4e3ebdd208fd335ed5715f634ac850d86ab5001ee852a7efd92e3a53  forge-ref-1.1.0.tar.gz
```

These signed hashes are retained on the original qualification workstation under gitignored `dist/`. Independent rebuilds are expected to produce different signed bytes.

## Independent host rebuild of `0432c52`

Workspace: `<independent-qualification-workspace>/src`  
Signing fingerprint: `43B7 AA64 4BC3 3E8A 942A  27C6 76EF 0F8F 97BE 49E0`

```
7070a77231cdbda6cc74232c566c69a7cc963d403dc1103f1aef475096cda458  forge-ref-1.0.0-1.noarch.rpm
15b2386df2d44349318ece8efca00c56a7ce814b8f42077676a0e30aac158aa2  forge-ref-1.0.0-1.src.rpm
304f774c4b6e866a0e111141eac58d97c1f09e06ad9a8b21c75c9f3da11436c6  forge-ref-1.1.0-1.noarch.rpm
0120251fcf8568e7dde8a564078c068447507af463ee80418189f7d3e7063577  forge-ref-1.1.0-1.src.rpm
d851d92b780bb7d508e209d90bd9a10e53b54b92247395c17b091fb71b9e0483  forge-ref_1.0.0-1_all.deb
619d6ac4c1adab34d97a9901264ade1fd2e2750c979c7d2a1eb937991798fa68  forge-ref_1.1.0-1_all.deb
d5efc4b28e8790fdb34e5dc9d64cea6095dd99d15f30cef5f8b92b8bef94dd7b  forge-ref-1.0.0.tar.gz
3e9df089a69a1d1b79eb67bec5e7a692382ed415006e608ecc782709619aff6d  forge-ref-1.1.0.tar.gz
```

The independent source-archive hashes differ from FINALITY because that rebuild predated the later `SOURCE_DATE_EPOCH=1700000000` clamp used by ASCENDANT.

## ASCENDANT rebuild on the independent qualification host

Workspace: `<independent-qualification-workspace>/src-ascendant`  
Signing fingerprint: `2978 4449 FD7A F142 A8BC  565B 5633 53A6 CB20 05BF`  
Checksum file: `qualification/independent/host/ascendant/SHA256SUMS`

```
421f1302497127069840cb02ec488c7e2303729f7de7004bfe138e799e479ac0  forge-ref_1.0.0-1_all.deb
7f744bb5852688b129483697deafb2406602be3112b22869b5e250d6884c5a2e  forge-ref_1.1.0-1_all.deb
ad3d7f03a805120634d1bd2b7c66c0b0883513468750ea3f238ff044991bcb32  forge-ref-1.0.0-1.noarch.rpm
76dcf03c750abc158f5739cc23da8332d8b6c67139f2cfa8415d23b8e3ed81b7  forge-ref-1.0.0-1.src.rpm
3e608c4a0396d556f3ac6d5b1b1b9e4e9070fb0156d43365d60d1dc92804a53d  forge-ref-1.1.0-1.noarch.rpm
c47a37a97fad39e59dbd35f262091426bbff8406cdbf1a2890f545ef0faeab8d  forge-ref-1.1.0-1.src.rpm
cbefebee98768487545e8d3f72453501c17170218ae454460d59bc009fb87241  forge-ref-1.0.0.tar.gz
a83f399a2460ca8a892ed570b92054e850999edaa815391ab4cd6206be936938  forge-ref-1.1.0.tar.gz
```

Unsigned reproducibility hashes, `SOURCE_DATE_EPOCH=1700000000`:

```
cbefebee98768487545e8d3f72453501c17170218ae454460d59bc009fb87241  source archive 1.0.0 MATCH
3940b5dab3984aa7888ee5e8568491bf26aedb4cfc188a5d6219f88e7750d355  unsigned RPM 1.0.0 MATCH
0352c1ed2d170ad16572ebe89c983b905d5101ab2b2e93db0424ba651fdc4cab  unsigned SRPM 1.0.0 MATCH
421f1302497127069840cb02ec488c7e2303729f7de7004bfe138e799e479ac0  DEB 1.0.0 MATCH
```

RPM header signing mutated the binary and source RPM bytes. The signed RPM hashes above therefore differ from the unsigned MATCH hashes. DEB signing in this workflow is detached, so the DEB file hash remained `421f1302...`.

## Cloud images used for disposable VMs

```
8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757  noble-server-cloudimg-amd64.img
4f88f4209de50813d8054ab97309e7169a580206a0c4ea04f375d36c4846d50e  Rocky-9-GenericCloud-Base.latest.x86_64.qcow2
846574c8a97cd2d8dc1f231062d73107cc85cbbbda56335e264a46e3a6c8ab2f  Fedora-Cloud-Base-Generic-43-1.6.x86_64.qcow2
6e94df2c1b3c5c20699813b15dd73710fcca8ee2648887c13e371abaf907ed28  debian-12-genericcloud-amd64.qcow2
```

Images remain under `<independent-qualification-workspace>/images` on the independent qualification host.

## Exact-commit `066c58d` rebuild on the independent qualification host

Workspace: `<independent-qualification-workspace>/src-066c58d`  
Evidence: `qualification/independent/host/exact-066c58d/SHA256SUMS`

Unsigned MATCH hashes:

```
c2e807d515471fa74a3aadf1e6d404421166c850712f4d036beece6b50e3364e  source archive 1.0.0
0696a1102db7eedf1a4a3f6dd72c90d1a5cbfcc4d5ddb8906878628ec3e95f77  unsigned RPM 1.0.0
912fafe169ae6026c2b12f439deadc557a1ad552faed6eb7770d494e695db5ca  unsigned SRPM 1.0.0
261cb6fd261dadbe582067258e970e312ac412da48d09ae3d5505dfaee76fd43  DEB 1.0.0
```

Signed hashes from that run:

```
ec52a3878ece1ef0e957c954296b539f9a76936a99934fc287cee32dbe3fbae9  forge-ref-1.0.0-1.noarch.rpm
2c4613259e65652d6acf6df07cba914d7198ef1d44c178480c3a768e9a2bf683  forge-ref-1.0.0-1.src.rpm
59904b0db8459f4ba538cc01702ed8424c833f12b0b6b169921cb08066880623  forge-ref-1.1.0-1.noarch.rpm
76af788e37a41cf2894486c62235f0361d8cbe3df5ca38ba1065da1082555525  forge-ref-1.1.0-1.src.rpm
261cb6fd261dadbe582067258e970e312ac412da48d09ae3d5505dfaee76fd43  forge-ref_1.0.0-1_all.deb
69484dc1d552c1e422e5c590379838ad67eb7b63b48a9e565cd9446d2478fb4a  forge-ref_1.1.0-1_all.deb
c2e807d515471fa74a3aadf1e6d404421166c850712f4d036beece6b50e3364e  forge-ref-1.0.0.tar.gz
8aff863f82d13ca5c26d41353e35ba757a5e61ab9c3e531d4939568d23e21c4b  forge-ref-1.1.0.tar.gz
```

## Exact-commit `32f3582` rebuild on the independent qualification host

Workspace: `<independent-qualification-workspace>/src-32f3582`  
Evidence: `qualification/independent/host/exact-32f3582/SHA256SUMS`  
Signing fingerprint: `2978 4449 FD7A F142 A8BC  565B 5633 53A6 CB20 05BF`

Unsigned MATCH hashes:

```
640c816409b96ff4215418e33e245967e0022d0ab64130ad7cb74b5be4737d4c  source archive 1.0.0
dc20fa706fdbdd77ef514bc0e91de297cd2f9aa97a5a8a10402f14c2946bb615  unsigned RPM 1.0.0
5dbaeb5aeb7fbbad13d304f3772ff72bfb3a9b56bd86edb93a7be29a4b11aba6  unsigned SRPM 1.0.0
b57f94cfe42b7004abc594c7f470739e7b336139476ef15c59d67f39d5bef7f4  DEB 1.0.0
```

Signed hashes from that run:

```
f06a7adf586e5e8cd2adbf065143c311ef0ba21c19efaa620932ce804871a16e  forge-ref-1.0.0-1.noarch.rpm
ffcc6df6e90123610888316e33a3718004b7749fdb97870ee1330e7c96d54d56  forge-ref-1.0.0-1.src.rpm
8820bcb926d653436c8edf9af08a0868fbc03c930a8380c8a0fdd2bc13cf02c8  forge-ref-1.1.0-1.noarch.rpm
585b44fa83e55732693a80220509a40e276fa65893d3d5a59207063fa1c51d07  forge-ref-1.1.0-1.src.rpm
b57f94cfe42b7004abc594c7f470739e7b336139476ef15c59d67f39d5bef7f4  forge-ref_1.0.0-1_all.deb
4ac8e86fbcca7cecb692de82aa686b1773280d13f948217344ec8625426c18a8  forge-ref_1.1.0-1_all.deb
640c816409b96ff4215418e33e245967e0022d0ab64130ad7cb74b5be4737d4c  forge-ref-1.0.0.tar.gz
632a6d2c61b1995ac6eed5db3d8c1edcde4b4e07b58687d8e086ea59bc665310  forge-ref-1.1.0.tar.gz
```

## SEAL clean checkout of `a205cdd`

Source commit: `a205cdd1bcac3c29c1e105c265e20cec5856e5a9`  
Hosts: Fedora 43 WSL for RPM; Ubuntu 24.04 container for DEB

Unsigned MATCH hashes:

```
833e090d9fbca632cbc54db14bbf8eeefdef919b305a0b0673b61e6374ec2a2f  source archive 1.0.0
db7eaaa6aaae1fb708d8e27f92928fdc400ee2a89847a25da3e11a7e3a9c40fb  unsigned RPM 1.0.0
88283f88fb822fda58e9918aa73b59c8f005487ef349bf4160789d11c9a89552  unsigned SRPM 1.0.0
de81e67b1ba460d982d72aed3aa7b624bf2e60eba847b7576b3dc2254a01d41a  DEB 1.0.0
```

These hashes differ from `32f3582` because `README.md` is included in the source archive and changed after that engineering commit.

## SEAL exact-commit `7152618` rebuild on the independent qualification host

Workspace: `<independent-qualification-workspace>/src-7152618`  
Evidence: `qualification/independent/host/seal-7152618/SHA256SUMS`

Unsigned MATCH hashes:

```
d110bc923d530c2246b52bbd50c5b0b70a5cb6453d54290ecb1a27f9a2befd59  source archive 1.0.0
d9d4d58a4a5a9489675be1f1a7458a9f7f2ad0b40dab54cd93b290c30635b94f  unsigned RPM 1.0.0
76163861e04a60d80a9b4996aef694901653de42faa94570df9d288b03ecc009  unsigned SRPM 1.0.0
031b5ac7c83206e06850af7e39afd25247ee65e5eb085edd268fc64d11e7d6c5  DEB 1.0.0
```

Nix two-build store path MATCH:

```
/nix/store/zgcmk8i74xiixwjsgqxqkrz8g47fzzmm-forge-ref-1.0.0
```

Signed hashes from that run:

```
d614512bc6e0d334d903f344728715eb369c377f8fa8a886145dc40259f4e9fd  forge-ref-1.0.0-1.noarch.rpm
3aa99bcde09f1f420e3d3e44cda2f3dbfc7f1ea1929ec3651282abcb5fa6ce43  forge-ref-1.0.0-1.src.rpm
29d371e26fb8109155281a934912d44e1beed12a3ee7987a9f5afd9e2f104d2c  forge-ref-1.1.0-1.noarch.rpm
a3a22dffeb7e2a6e808cc9b0b24c191a1c300a7ec8f32f31080d4848aba3f1fc  forge-ref-1.1.0-1.src.rpm
031b5ac7c83206e06850af7e39afd25247ee65e5eb085edd268fc64d11e7d6c5  forge-ref_1.0.0-1_all.deb
4835e47933f9b21c38bde5bd91aed4fae98a8827ebc5b8c6dd0a70a5a45aea38  forge-ref_1.1.0-1_all.deb
d110bc923d530c2246b52bbd50c5b0b70a5cb6453d54290ecb1a27f9a2befd59  forge-ref-1.0.0.tar.gz
1c86ba90044b6cf4539ea5b656fdfae0e1b03e2d16ab7b79f0b5392f83d45d04  forge-ref-1.1.0.tar.gz
```

## Restoration

1. Check out the intended source revision.
2. On an RPM host: `./scripts/build-rpm.sh 1.0.0 1.1.0`
3. On a DEB host: `./scripts/build-deb.sh 1.0.0 1.1.0`
4. `./scripts/generate-test-keys.sh && ./scripts/sign-artifacts.sh`
5. Compare unsigned rebuilds with `./scripts/reproducibility.sh`

Do not expect signed RPM hashes to match a previous signing key.

## LEGACY local archive

Archive: `<local-archive-root>\v1.0.0\forge-v1.0.0-legacy-archive.tar.gz`  
SHA-256: `17b27cdef279d1545ac3d8833ffcfaeba969944cf431936814281d1142ed4b21`  
Independent-host copy: `<independent-qualification-workspace>/legacy-archive-v1.0.0/forge-v1.0.0-legacy-archive.tar.gz`  
Qualified source: `25f8f2637fc817ff8c5a96bbc068edd5a54e896b`  
Tag target: `aa76c7c6dbebfdedbd545bcad7e7e15be6d66528`

Restore with the `RESTORE.md` file stored beside the archive. Verify `SHA256SUMS` after extraction. This archive is local qualification evidence, not a published binary release.
