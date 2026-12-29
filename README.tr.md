<p align="center">
  <img src="docs/banner.tr.png" alt="StayFocused" width="100%">
</p>

<p align="center"><a href="README.md">English</a> · <a href="README.de.md">Deutsch</a> · <b>Türkçe</b></p>

<p align="center"><a href="https://maxseidlitz.github.io/StayFocused/?lang=tr"><b>🌐 Web sitesi</b></a></p>

<p align="center">
  <a href="https://github.com/maxseidlitz/StayFocused/releases/latest/download/StayFocused.dmg"><img alt="Mac için indir" src="https://img.shields.io/badge/%E2%AC%87%EF%B8%8F_Mac_i%C3%A7in_indir-StayFocused.dmg-2EA44F?style=for-the-badge" height="48"></a>
</p>

<p align="center">
  <img alt="macOS 26+" src="https://img.shields.io/badge/macOS-26%2B-000000?logo=apple&logoColor=white">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-blue"></a>
</p>

A'dan B'ye, B'den C'ye atlamaya karşı küçük bir macOS menü çubuğu uygulaması. Bir görev, bir süre ve izin verilen uygulamaları seçersin. Başka bir yere geçersen tüm ekran seni uyarır: **Geri dön!**

Hiçbir şeyi kilitlemez. Bir şeye kısaca bakabilirsin, sadece farkında olursun.

## Kurulum

**macOS 26 (Tahoe) veya daha yeni** bir Mac gerekir ( menüsü → Bu Mac Hakkında). Windows'ta ve eski macOS sürümlerinde çalışmaz.

1. **[StayFocused.dmg dosyasını indir](https://github.com/maxseidlitz/StayFocused/releases/latest/download/StayFocused.dmg)** ve aç.
2. **StayFocused**'ı **Applications** (Uygulamalar) klasörüne sürükle.
3. Uygulamalar'dan StayFocused'ı aç. macOS uygulamayı doğrulayamadığını söyler: **Bitti**'ye tıkla (“Çöp Sepeti'ne Taşı” değil).
4. **Sistem Ayarları → Gizlilik ve Güvenlik** bölümünü aç, aşağı kaydır, **Yine de Aç**'a tıkla ve onayla.

Hazır. Menü çubuğunun sağ üstünde hedef simgesi ◎ görünür.

Uygulama Mac'inin dilini kullanır. Dili Ayarlar'dan (⚙) değiştirebilirsin.

> **3. ve 4. adım neden gerekli?** Uygulama Apple tarafından onaylanmadı (bunun için ücretli bir geliştirici hesabı gerekir), bu yüzden macOS bir kez sorar. Bunu yalnızca bu sayfadan indirdiğin DMG için yap.

## Özellikler

- ☕ **Kısa mola:** 5 saniye nefes, sıradaki adımını not et, sonra bilinçli 2 dakika serbest
- 👋 **Geri dönüş yolun:** sıradaki adım panelde kalır; 5 dakikadan uzun bir kilitten sonra küçük bir kart nerede kaldığını gösterir
- ➕ Süre dolunca **+10 dakika**: aynı görev, geçmişte aynı kayıt
- 🅿️ **Düşünce park et:** `⌃⌥P` fikri kaydeder, liste görev bitince gelir
- 🐇 **Zıplama radarı:** görev yokken çok uygulama değiştirirsen nazik bir uyarı (kapatılabilir)
- 🎯 Görev ve kalan süre menü çubuğunda, Dock simgesi yok
- 🪟 Başlarken ve “Göreve dön”e tıklayınca izin verilmeyen tüm uygulamalar gizlenir
- 🚨 Tüm ekranlarda tam ekran uyarı; kartın dışındaki tıklamalar geçer
- ➕ Başka uygulamalara yalnızca sen izin verirsen
- 📊 Geçmiş: uygulama başına süre, odak ve dikkat dağınıklığı ayrı; kaç kez geri döndüğün de görünür
- 😴 Uyku ve kilit ekranında duraklar
- 🌍 İngilizce, Almanca, Türkçe: Mac'in dilini izler
- 🚀 Mac açılınca başlar (Ayarlar'dan kapatılabilir)

## Ekran görüntüleri

| Yeni görev | Çalışıyor |
| :---: | :---: |
| <img src="docs/screenshots/tr/auswahl.png" width="340" alt="Yeni görev"> | <img src="docs/screenshots/tr/laufend.png" width="340" alt="Çalışıyor"> |

| Kısa mola | Zıplama radarı |
| :---: | :---: |
| <img src="docs/screenshots/tr/pause.png" width="420" alt="Kısa mola"> | <img src="docs/screenshots/tr/radar.png" width="300" alt="Zıplama radarı"> |

<img src="docs/screenshots/tr/warnung.png" alt="Tam ekran uyarı" width="100%">
<p align="center"><img src="docs/screenshots/tr/historie.png" width="520" alt="Geçmiş"></p>

<sub>Uygulamadan gerçek ekran görüntüleri, örnek verilerle.</sub>

## Gizlilik ve güvenlik

- Ağ erişimi yok, hesap yok, izleme yok
- Erişilebilirlik veya ekran kaydı izni istemez
- Geçmiş Mac'inde kalır: `~/Library/Application Support/StayFocused/history.json`
- DMG, bu kaynak koddan [GitHub Actions](.github/workflows/build.yml) ile oluşturulur

İsteğe bağlı kontrol: ilk komutun çıktısını [sürüm sayfasındaki](https://github.com/maxseidlitz/StayFocused/releases/latest) `StayFocused.dmg.sha256` ile karşılaştır ya da ikinci komutla dosyanın nerede oluşturulduğunu doğrula (GitHub CLI gerekir).

```bash
shasum -a 256 ~/Downloads/StayFocused.dmg
```

```bash
gh attestation verify ~/Downloads/StayFocused.dmg -R maxseidlitz/StayFocused
```

## Güncelleme ve kaldırma

**Güncelleme:** uygulamadan çık (paneldeki ⏻), yeni DMG'yi indir ve Uygulamalar'daki uygulamanın üzerine yaz. macOS yine “Yine de Aç” ister.

**Kaldırma:** Ayarlar'dan “Açılışta başlat”ı kapat, çık, uygulamayı Çöp Sepeti'ne taşı. Geçmişi de silmek için `~/Library/Application Support/StayFocused` klasörünü kaldır.

## Kendin derle

Xcode Command Line Tools gerekir (`xcode-select --install`). `./build.sh` Uygulamalar'a kurar, `./build.sh dmg` DMG oluşturur. Yeni sürüm için `build.sh` içindeki `VERSION` değerini artır ve `main` dalına birleştir. İzinler tüm uygulama içindir, tek pencere veya web sitesi için değil.

```bash
git clone https://github.com/maxseidlitz/StayFocused.git
```

```bash
cd StayFocused && ./build.sh
```
