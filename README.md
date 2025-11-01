# 🧠 EchoMind

EchoMind, yapay zeka destekli empatik sohbet deneyimi sunan bir iOS mental sağlık uygulamasıdır. Kullanıcılara duygusal destek sağlar, duygu durumlarını takip eder ve ilerlemelerini görselleştirir.

![EchoMind App Icon](app-screenshot.png)

## ✨ Özellikler

### 🏠 Ana Sayfa
- Günlük duygu durumu kaydı
- Hızlı istatistikler ve özetler
- Günlük hedefler ve ilerleme takibi
- Hızlı sohbet erişimi

### 💬 AI Destekli Sohbet
- Gemini 2.0 Flash ile güçlendirilmiş empatik AI asistan
- Kriz tespiti ve yönlendirme
- Çevrimdışı mod desteği
- Mesaj geçmişi ve cache yönetimi

### 📊 İlerleme Takibi
- Duygu durumu grafikleri ve trendler
- Aylık/haftalık raporlar
- Başarılar ve rozetler
- Kişiselleştirilmiş öneriler

### 👤 Profil & Ayarlar
- Kullanıcı profil yönetimi
- Uygulama ayarları
- Premium özellikler
- Bildirim tercihleri

## 🛠 Teknolojiler

- **SwiftUI** - Modern UI framework
- **Supabase** - Backend ve authentication
- **Gemini 2.0 Flash** - AI sohbet asistanı
- **Swift Package Manager** - Dependency management

## 📋 Gereksinimler

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## 🚀 Kurulum

### 1. Repository'yi klonlayın

```bash
git clone https://github.com/doguner1/EchoMind.git
cd EchoMind
```

### 2. Config dosyasını oluşturun

`EchoMind/Config/Config.plist.example` dosyasını `Config.plist` olarak kopyalayın ve gerçek API anahtarlarınızı ekleyin:

```bash
cp EchoMind/Config/Config.plist.example EchoMind/Config/Config.plist
```

### 3. API Anahtarlarını ekleyin

`Config.plist` dosyasını açın ve şu anahtarları doldurun:
- `GEMINI_API_KEY` - Google Gemini API anahtarınız
- `OPENAI_API_KEY` - OpenAI API anahtarınız (opsiyonel)
- `SUPABASE_ANON_KEY` - Supabase anonymous key'iniz
- `SUPABASE_URL` - Supabase proje URL'iniz

### 4. Xcode'da açın ve çalıştırın

```bash
open EchoMind.xcodeproj
```

Xcode'da projeyi açın, bir simülatör veya cihaz seçin ve çalıştırın (⌘R).

## 📁 Proje Yapısı

```
EchoMind/
├── Config/              # Konfigürasyon dosyaları
├── Core/                # Ana özellik modülleri
│   ├── Authentication/  # Kimlik doğrulama
│   ├── Chat/            # AI sohbet özellikleri
│   ├── Home/            # Ana sayfa
│   ├── Progress/        # İlerleme takibi
│   ├── Profile/         # Profil yönetimi
│   └── ...
├── Shared/              # Paylaşılan bileşenler
│   ├── Components/      # UI bileşenleri
│   ├── Services/        # Servis katmanı
│   └── Models/          # Veri modelleri
└── Resources/           # Asset'ler ve kaynaklar
```

## 🔐 Güvenlik

⚠️ **Önemli**: `Config.plist` dosyası `.gitignore` içinde tutulmaktadır. API anahtarlarınızı asla repository'ye commit etmeyin.

- Yerel `Config.plist` dosyanızı git'e eklemeyin
- API anahtarlarınızı başkalarıyla paylaşmayın
- Production'da environment variables kullanmayı düşünün

## 🧪 Testler

Unit testleri çalıştırmak için:

```bash
# Xcode'da Test (⌘U) veya terminal'de:
xcodebuild test -scheme EchoMind -destination 'platform=iOS Simulator,name=iPhone 15'
```

## 📝 Lisans

Bu proje özel bir projedir. Tüm hakları saklıdır.

## ⚠️ Yasal Uyarı

EchoMind profesyonel terapinin yerini almaz. Acil durumlarda lütfen:
- **182** (Alo 182) kriz hattını arayın
- En yakın sağlık kuruluşuna başvurun
- Acil servis: **112**

## 🤝 Katkıda Bulunma

Katkılarınızı bekliyoruz! Lütfen:
1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add some amazing feature'`)
4. Push yapın (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📞 İletişim

Sorularınız veya önerileriniz için issue açabilirsiniz.

---

Made with ❤️ using SwiftUI

