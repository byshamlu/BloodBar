# BloodBar

[English](README.md)

macOS menü çubuğunda CPU, RAM ve ağ hızını; panelinde ayrıca disk, pil ve en çok bellek kullanan uygulamaları gösteren, Blood ile yazılmış küçük bir uygulama.

## Kurulum

Apple Silicon bir Mac ve macOS 15 veya üstü gerekir.

1. **[BloodBar.zip'i indirin](https://github.com/byshamlu/BloodBar/releases/latest/download/BloodBar.zip)** ve açın.
2. BloodBar'ı Uygulamalar klasörüne taşıyın.
3. Uygulamayı açın. Apple Developer ID ile imzalı olmadığı için macOS ilk seferde engeller; uyarıyı kapatın.
4. **Sistem Ayarları → Gizlilik ve Güvenlik** sayfasında aşağı inip BloodBar için **Yine de Aç**'a basın.

## Derleme ve çalıştırma

Apple Silicon bir Mac, Xcode Command Line Tools ve Blood 0.0.27 gerekir.

```sh
./packaging/build.sh
open build/BloodBar.app
```

Kendi Mac'inizde derlediğiniz uygulama uyarı vermeden açılır.

- **Sol tık:** Paneli açar veya kapatır. `Esc` ve başka bir yere tıklamak da kapatır.
- **Sağ tık:** Ayarlar ve Çıkış menüsünü açar.

Arayüz, macOS'un tercih edilen diller listesindeki ilk desteklenen dilde açılır (Türkçe veya İngilizce). Hiçbiri yoksa İngilizce kullanılır. Panelin camı Ayarlar'dan Gül veya Siyah seçilir; sistem temasını izlemez. macOS'ta "Hareketi azalt" açıksa kan animasyonu durur.

Menü çubuğunda ağ hızı kısa yazılır: `↓820K` saniyede 820 KB, `↓4,2M` saniyede 4,2 MB demektir. Yine de sığmazsa gizlenir ve yalnızca panelde görünür. Yer açmak için Ayarlar'dan CPU veya belleği kapatın.

## Denetimler

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood lint && blood test
blood build bloodbar.probe.main -o build/probe && ./build/probe 5
```

`probe`, ölçümleri terminale yazar ve `iostat` ile `vm_stat` çıktılarıyla karşılaştırmaya yarar.

## Lisans

[MIT](LICENSE). Uygulama Blood'un bazı parçalarını da içerir; onların lisans ve bildirimleri `BloodBar.app/Contents/Resources/Licenses` klasöründedir.
