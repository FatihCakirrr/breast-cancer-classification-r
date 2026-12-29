# Coimbra verisiyle sınıflandırma

**[Canlı demoyu aç](https://coimbra-model-lab.cheekyraven16.chatgpt.site)** · R kurmadan model ve karar eşiği seçerek önceden hesaplanmış sonuçları incele.

[English and reference results](README.md)

Bu R uygulaması, beş modelin hatalarını aynı 116 gözlem üzerinden karşılaştırır. R Shiny arayüzü İngilizcedir. Yalnızca eğitim amaçlıdır. Klinik tanı veya kişisel risk hesabı için kullanılmaz.

## RStudio ile başlatma

Klasörü açıp çalışma dizinini bu klasöre ayarla. R konsolunda sırayla çalıştır.

```r
source("install.R")
source("breast-cancer-classification.R")
shiny::runApp(".", launch.browser = TRUE)
```

İlk kurulum internet bağlantısı gerektirir. Uygulamayı Esc ile kapatabilirsin. Komut satırında otomatik kontroller için proje klasöründe `Rscript tests/check.R` çalıştır.

## Ekranı okuma

- **Confusion matrix** menüsünden modeli seç. Satırlar gerçek, sütunlar tahmin edilen grubu gösterir. Control sağlıklı kontrol (1), Case hasta (2) anlamına gelir.
- **Positive if score reaches** kaydırıcısını 0,50’den 0,80’e çıkar. Beş model için eşik değişir. Daha az kişiye pozitif sınıf atanır veya sayı aynı kalır. ROC eğrisi ve AUC tüm eşikleri kullandığından değişmez.
- **PDF report** seçili matris, karşılaştırma tablosu ve ROC eğrilerini içerir. **CSV** güncel eşikteki metrikleri verir. Komut satırı çalıştırması ayrıca results klasörüne kat numaralarını, gözlem bazında model skorlarını ve R sürüm bilgilerini kaydeder.
- **Forest permutation importance** grafiği, her değişkenin değerleri karıştırıldığında ormanın doğruluğunun ortalama ne kadar değiştiğini gösterir. Nedensellik göstermez.

## Sonuçların sınırları

Her gözlem yalnızca kendi eğitiminde yer almadığı modelle puanlanır. Beş katın her birinde sınıf oranları korunmaya çalışılır. Eksik değer varsa medyan, ardından ortalama ve standart sapma yalnızca eğitim kısmından hesaplanır. Orijinal CSV'de eksik değer yoktur.

Referans çalıştırmada 0,50 eşiğinde SVM 64 vakanın 49’unu, 52 kontrolün 37’sini doğru sınıflandırdı. Duyarlılık %76,6 ve özgüllük %71,2 oldu. KNN yalnızca bir gözlem daha az doğru sınıflandırdı. Farklı kat dağılımları sıralamayı değiştirebilir. Eski sonuçlarda pozitif grup ve değerlendirme yöntemi farklıydı.

Örnek sentetik satır için `source("example.R")` çalıştır. Bu ayrı örnek performans tablosuna dahil edilmez. Gerçek kişilere ait sağlık verilerini paylaşma.

Kod için [MIT](LICENSE), Patrício ve arkadaşlarının [UCI Coimbra verisi](https://doi.org/10.24432/C52P59) için [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) geçerlidir. Ayrıntılı kaynakça ve sürümler İngilizce rehberdedir.
