# 🎮 Silkroad Online Server - Çapraz Platform Scriptler

## 📦 Dosya Listesi

### Windows (.bat)
- `manage.bat` - Ana yönetim menüsü (ÖNERİLEN)
- `install.bat` - Tek komut kurulum
- `stop.bat` - Container'ları durdur
- `restart.bat` - Yeniden başlat
- `logs.bat` - Log görüntüleme
- `status.bat` - Durum kontrolü
- `backup.bat` - Backup al

### Linux/macOS (.sh)
- `manage.sh` - Ana yönetim menüsü (ÖNERİLEN)
- `install.sh` - Tek komut kurulum

---

## 🚀 Hızlı Başlangıç

### Windows 🪟

**Çift tıklama ile:**
1. `manage.bat` dosyasına **çift tıklayın**
2. Menüden **"1"** seçin (İlk kurulum)
3. Bekleyin (15-20 dakika)
4. Web GUI: http://localhost:6080

**veya Komut satırından:**
```cmd
manage.bat
```

### Linux/macOS 🐧

**Terminal'den:**
```bash
chmod +x manage.sh
./manage.sh
```

**veya Tek komut kurulum:**
```bash
chmod +x install.sh
./install.sh
```

---

## 📋 Yönetim Menüsü

Her iki platformda da `manage` scripti şu özellikleri sunar:

```
================================================
  Silkroad Online Server - Yönetim Paneli
================================================

1. 🚀 Kurulum ve Başlatma (İlk Kurulum)
2. ▶️  Container'ları Başlat
3. ⏹️  Container'ları Durdur
4. 🔄 Container'ları Yeniden Başlat
5. 📊 Durum Kontrolü
6. 📋 Logları Görüntüle
7. 🧪 Windows Features Kontrolü
8. 💾 Backup Al
9. 🗑️  Temiz Kurulum
10. 🌐 Web GUI'yi Aç
0. ❌ Çıkış
```

---

## 💡 Kullanım Örnekleri

### İlk Kurulum

**Windows:**
```cmd
REM Çift tıklama
manage.bat

REM veya
install.bat
```

**Linux:**
```bash
./manage.sh
# veya
./install.sh
```

### Container'ları Başlat

**Windows:**
```cmd
REM Menüden
manage.bat → 2

REM veya
docker-compose -f docker-compose-ready.yml up -d
```

**Linux:**
```bash
./manage.sh
# Menüden 2 seçin

# veya
docker-compose -f docker-compose-ready.yml up -d
```

### Logları Görüntüle

**Windows:**
```cmd
REM Menüden
manage.bat → 6

REM veya
logs.bat
```

**Linux:**
```bash
./manage.sh
# Menüden 6 seçin

# veya
docker logs -f sro-server
```

### Backup Al

**Windows:**
```cmd
REM Menüden
manage.bat → 8

REM veya
backup.bat
```

**Linux:**
```bash
./manage.sh
# Menüden 8 seçin
```

### Durum Kontrolü

**Windows:**
```cmd
REM Menüden
manage.bat → 5

REM veya
status.bat
```

**Linux:**
```bash
./manage.sh
# Menüden 5 seçin
```

---

## 🔧 Script Özellikleri

### manage.bat / manage.sh
✅ Tek ekrandan tüm işlemler
✅ Renkli menü
✅ Durum gösterimi
✅ Hata kontrolü
✅ Otomatik tarayıcı açma

### install.bat / install.sh
✅ Tek komut kurulum
✅ Docker kontrolü
✅ Klasör oluşturma
✅ İlerleme takibi
✅ MSSQL hazır olana kadar bekler
✅ Wine kurulumu tamamlanana kadar bekler
✅ Otomatik Web GUI açar

### logs.bat
✅ SRO Server logları
✅ MSSQL logları
✅ Her ikisi birden
✅ Windows Features kontrolü

### backup.bat
✅ MSSQL veritabanı backup
✅ Config dosyaları backup
✅ Tarih/saat damgalı klasör
✅ Otomatik organizasyon

### status.bat
✅ Container durumu
✅ Port kontrolü (1433, 5900, 6080)
✅ Windows Features listesi
✅ Disk kullanımı

---

## 🐛 Sorun Giderme

### Script çalışmıyor

**Windows:**
```cmd
REM PowerShell execution policy hatası
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

REM veya
manage.bat
```

**Linux:**
```bash
# İzin hatası
chmod +x *.sh

# Çalıştır
./manage.sh
```

### Docker bulunamadı

**Windows:**
1. Docker Desktop'ı indirin: https://www.docker.com/products/docker-desktop
2. Kurun ve bilgisayarı yeniden başlatın
3. Docker Desktop'ı açın
4. Script'i tekrar çalıştırın

**Linux:**
```bash
# Docker kur
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Docker Compose kur
sudo apt-get install docker-compose

# Kullanıcıyı docker grubuna ekle
sudo usermod -aG docker $USER
newgrp docker
```

### Container başlamıyor

Her iki platformda:
```bash
# Logları kontrol et
docker logs sro-server

# Yeniden başlat
docker-compose -f docker-compose-ready.yml restart

# Temiz kurulum
docker-compose -f docker-compose-ready.yml down -v
# Sonra yeniden kur
```

---

## 📖 Detaylı Dokümantasyon

- **README-COMPLETE.md** - Tam kullanım kılavuzu
- **WINDOWS-FEATURES.md** - Windows özellikleri detayları
- **WEB-GUI-FIX.md** - Web GUI sorun giderme
- **PASSWORD-FIX.md** - MSSQL şifre sorunları
- **MSSQL-GUIDE.md** - MSSQL kullanımı
- **SILKROAD-ODBC-GUIDE.md** - ODBC konfigürasyonu

---

## ✅ Hızlı Referans

| İşlem | Windows | Linux |
|-------|---------|-------|
| Ana Menü | `manage.bat` | `./manage.sh` |
| İlk Kurulum | `install.bat` | `./install.sh` |
| Başlat | Menü → 2 | Menü → 2 |
| Durdur | Menü → 3 | Menü → 3 |
| Loglar | Menü → 6 | Menü → 6 |
| Backup | Menü → 8 | Menü → 8 |
| Durum | Menü → 5 | Menü → 5 |

---

## 🎉 En Kolay Yöntem

### Windows 🪟
1. `manage.bat` dosyasına **çift tıklayın**
2. **"1"** tuşuna basın
3. **Enter**
4. Kahvenizi alın ☕ (15-20 dakika)
5. Web GUI otomatik açılır!

### Linux 🐧
1. Terminal açın
2. `./manage.sh` yazın
3. **"1"** tuşuna basın
4. Kahvenizi alın ☕ (15-20 dakika)
5. http://localhost:6080 adresini açın

**Hepsi bu kadar! 🚀**

---

## 💬 İpuçları

1. **İlk kurulumda sabırlı olun** - .NET 3.5 kurulumu uzun sürer
2. **manage scripti kullanın** - En pratik yöntem
3. **Düzenli backup alın** - Menü → 8
4. **Logları kontrol edin** - Hata varsa Menü → 6
5. **Durum kontrolü yapın** - Her şey çalışıyor mu? Menü → 5

---

## 🆘 Yardım

Script'lerle ilgili sorun yaşarsanız:

1. `manage` scriptini kullanın (Menü → 5 ile durum kontrolü)
2. Logları kontrol edin (Menü → 6)
3. README-COMPLETE.md dosyasını okuyun
4. Container'ları yeniden başlatın (Menü → 4)

**Keyifli oyunlar! 🎮**
