# Y7 KRD — Mod Menu bo 8 Ball Pool (iOS)

Menu-ya dylib (Theos tweak) bo **8 Ball Pool** ya iOS, bi navê **Y7 KRD** — dîzayn sor/reş.

---

## 1. Taybetmendî (features)

| Bişkok | Çi dike |
|---|---|
| **Auto Play** | gava dor tê te, lêdan bixweber tê dayîn |
| **Aim Assist (guideline)** | xeta nîşanê dirêjtir û rasttir dike |
| **Long Guideline** | xeta nîşanê ya pir dirêj |
| **Show Angles** | hejmarên goşeyan li ser maseyê |
| **VIP Badge — Y7 KRD** | badge-ya sor "Y7 KRD VIP" li jorê ekranê |
| **Unlock Skins (local)** | hemû skin/kaşan vekirî xuya dibin |
| **Unlock Cues (local)** | hemû cue vekirî xuya dibin |
| **Level / Rank Spoof** | level/rank ê xwe nîşan dide (nivîsa menu-yê) |
| **Anti-Ban (hide mod)** | modê ji lêgerînên tespîtê vedişêre |
| **Hide Jailbreak Traces** | file/urên jailbreak, canOpenURL, environment têne veşartin |
| **Intro Splash Y7 KRD** | dema lîstik vedibe 2–3 çirke "Y7 KRD" xuya dibe |
| **Skip Loading Movies** | vîdyoyên destpêkê tên derbaskirin |
| **Cue Power slider** | hêza lêdanê x1.0 → x2.0 |
| **Assist Strength slider** | hêza alîkariyê 0–100% |

Menu bi tilî tê kişandin (drag), bi bitiklê tê vekirin û girtin.

---

## 2. Çawa tê çêkirin (build)

### Rêya A — bi Mac + Theos (ya herî baş)
```bash
git clone --recursive https://github.com/theos/theos.git ~/theos
~/theos/bin/install-theos
cd y7krd-8ball
export THEOS=~/theos
make package FINALPACKAGE=1
```
Encam: `packages/com.y7krd.eightball_1.0.0_iphoneos-arm.deb`
û `dylib`: `.theos/obj/debug/Y7KRD.dylib`

### Rêya B — bê Mac (GitHub Actions, belaş)
1. Projeyê bixe repositoriyeke GitHub (`.github/workflows/build.yml` jî tê de ye)
2. Actions → `build-y7krd` → Run workflow
3. Dema xelas bû, `Y7KRD-build` artifact dakêşîne → tê de `.dylib` û `.deb`

---

## 3. Sazkirin (install)

**Heke cîhaza te jailbreak e (Dopamine / palera1n / unc0ver):**
```bash
scp packages/*.deb root@IP_IPHONE:/var/mobile/
ssh root@IP_IPHONE "dpkg -i /var/mobile/com.y7krd.eightball_1.0.0_iphoneos-arm.deb; killall -9 '8 Ball Pool'"
```

**Heke jailbreak tune (TrollStore / ESign / TrollFools / Sideloadly):**
1. IPA ya **decrypted** a 8 Ball Pool bistîne
2. `Y7KRD.dylib` têxe nav `Payload/8 Ball Pool.app/Frameworks/` (an bi TrollFools → "Inject dylib")
3. `insert_dylib`:
```bash
insert_dylib --inplace --strip-codesig \
  @executable_path/Frameworks/Y7KRD.dylib \
  "Payload/8 Ball Pool.app/8 Ball Pool"
```
4. IPA'yê dîsa zip bike û bi TrollStore/ESign saz bike

---

## 4. Girîng — rastiyên teknîkî

- 8 Ball Pool bi **Unity / IL2CPP** hatiye çêkirin. Ji ber wê her hook **bi nav** tê dîtin, ne bi offset. Heke nav di guhertoya te de nebin, ew bişkok tenê tiştek nakin (lîstik naşikê).
- **Skin, cue, coin, level, VIP** li ser **servera Miniclip** in. Dylib tenê ya ku **ekrana te** nîşan dide diguherîne — ew tişt **nayêne hesabê te yê rastîn**. Tu carî coin/skin ên rastîn pê nayê zêdekirin.
- **Auto Play / guideline** li ser clientê dixebitin, lê lîstika online ya bi pere ye — server dikare lêdanên nenormal tespît bike.
- Navên class/method ên Unity her rojê diguherin. Ji bo dîtina navên nû: menu → **Dump Classes** → file `Documents/y7krd_classes.txt`. Navan li `Y7Bridge.m` (tabloyên `Y7_LEVEL_CLASSES`, `Y7_SKIN_CLASSES`, `Y7_POWER_CLASSES`, `Y7_GUIDE_CLASSES`, `Y7_TURN_CLASSES`) binivîse û dîsa build bike.

---

## 5. Avahiya projeyê

```
y7krd-8ball/
├── Makefile                # Theos
├── control                 # package info
├── Y7KRD.plist             # filter: com.miniclip.8ballpool
├── Tweak.xm                # boot + intro splash + badge
├── Y7Menu.m                # menu-ya floating (UI)
├── Y7Config.m              # settings (NSUserDefaults)
├── Y7IL2CPP.m              # IL2CPP bridge + class dumper
├── Y7Bridge.m              # hooks: level, skin, power, guide, turn
├── Y7Guard.m               # anti-detection
├── Headers/                # .h files
├── build.sh
└── .github/workflows/build.yml
```

---
Y7 KRD · v1.0.0
