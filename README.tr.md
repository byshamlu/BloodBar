# BloodBar

[English](README.md)

macOS menü çubuğunda CPU, RAM ve ağ hızını; panelinde ayrıca disk, pil ve en çok bellek kullanan uygulamaları gösteren, Blood ile yazılmış küçük bir uygulama.

![BloodBar paneli Rose, Black ve Graphite camda; CPU, bellek, disk, ağ, pil ve en çok bellek kullanan uygulamalar](docs/panel.png)

*Panelin üç camı, örnek değerlerle.*

## Kurulum

Apple Silicon bir Mac ve macOS 15 veya üstü gerekir.

1. **[BloodBar.zip'i indirin](https://github.com/byshamlu/BloodBar/releases/latest/download/BloodBar.zip)** ve açın.
2. BloodBar'ı Uygulamalar klasörüne taşıyın.
3. Uygulamayı açın. Apple Developer ID ile imzalı olmadığı için macOS ilk seferde engeller; uyarıyı kapatın.
4. **Sistem Ayarları → Gizlilik ve Güvenlik** sayfasında aşağı inip BloodBar için **Yine de Aç**'a basın.

Bunu yalnızca bir kez yaparsınız. İmzasız bir uygulamaya izin vermek istemiyorsanız kendiniz derleyin: kendi Mac'inizde derlenen uygulama uyarı vermeden açılır.

## Kullanım

- **Sol tık:** Paneli açar veya kapatır. `Esc` ve başka bir yere tıklamak da kapatır.
- **Sağ tık:** Settings ve Quit menüsünü açar.
- **Oturum açılışında başlatmak için:** Sistem Ayarları → Genel → Giriş Öğeleri'ne BloodBar'ı ekleyin.

Arayüz İngilizcedir. Panelin camı Settings'ten Rose, Black veya Graphite seçilir; sistem temasını izlemez. macOS'ta "Hareketi azalt" açıksa kan animasyonu durur.

Menü çubuğunda ağ hızı kısa yazılır: `↓820K` saniyede 820 KB, `↓4.2M` saniyede 4,2 MB demektir. Yine de sığmazsa gizlenir ve yalnızca panelde görünür. Yer açmak için Settings'ten CPU veya belleği kapatın.

### Uyarılar

BloodBar şu durumlarda bildirim gönderir:

- CPU kullanımı beş dakika boyunca %90 veya üstünde kalırsa
- Bellek kullanımı %90'a ulaşırsa
- Diskte 10 GB'tan az yer kalırsa

Sınırları Settings'ten değiştirebilir, istemediğiniz uyarıyı kapatabilirsiniz. macOS bildirim iznini bir kez sorar; izin vermezseniz uyarılar görünmez.

## Derleme ve çalıştırma

Apple Silicon bir Mac, Xcode Command Line Tools ve Blood 0.0.30 gerekir.

```sh
./packaging/build.sh
open build/BloodBar.app
```

Kendi Mac'inizde derlediğiniz uygulama uyarı vermeden açılır.

## Diğer tasarımlar

Üç deneme tasarımı aynı kaynaktan derlenir; indirilen pakette yoktur.

### Wide

BloodBarWide açıldığında iki sütunlu panel görünür. CPU grafiği, ortalama ve tepe değerleri için 30 saniye veya 2 dakika seçin. Sağdaki çubuklar en çok bellek kullanan beş uygulamanın toplam RAM içindeki payını gösterir. Standart uygulamayla menü çubuğu ve tema tercihlerini paylaşır.

```sh
./packaging/build.sh --wide
open build/BloodBarWide.app
```

### Pulse

Kartlar CPU, bellek ve ağ hızlarını bir önceki ölçümle karşılaştırır. Disk, pil ve uygulamalar için Details düğmesini kullanın. [Önizleme](design/pulse.svg)

```sh
./packaging/build.sh --pulse
open build/BloodBarPulse.app
```

### Glass

Sistem camı üzerinde CPU geçmişini, bellek ve disk kullanımını gösterir. Settings içinden açık veya koyu cam seçebilirsiniz. [Örnek verilerle önizleme](design/glass.svg).

```sh
./packaging/build.sh --glass
open build/BloodBarGlass.app
```

## Denetimler

```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood lint && blood test
blood build bloodbar.probe.main -o build/probe && ./build/probe 5
```

`probe`, ölçümleri terminale yazar ve `iostat` ile `vm_stat` çıktılarıyla karşılaştırmaya yarar.

Her push'ta aynı denetimler ve uygulama derlemesi GitHub Actions'ta çalışır.

## Lisans

[MIT](LICENSE). Uygulama Blood'un bazı parçalarını da içerir; onların lisans ve bildirimleri `BloodBar.app/Contents/Resources/Licenses` klasöründedir.
