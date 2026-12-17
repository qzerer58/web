# Babil IPC — Bağımsız kurulum

Bu paket Al-İmam Sadık Eğitim Hastanesi için üç dilli enfeksiyon kontrol uygulamasıdır. Sunucu kodu, tarayıcı arayüzü, yerel görseller, veri tabanı şeması, testler ve kurulum komutları dahildir. Dışarıdan yapay zekâ hesabı, API anahtarı veya ek bir kimlik hizmeti gerekmez.

## Satın almadan önce

Önce hastanenin bilgi işlem birimine Linux sunucu ve kurum içi adres sağlayıp sağlayamadığını sorun. Bunlar hazırsa ayrıca ticari alan adı veya barındırma satın almanız gerekmeyebilir. Kurum içi kurulum için kurum DNS kaydı ve HTTPS sertifikası planlayın.

Aşağıdaki hazır kurulum Linux, Docker Engine, Docker Compose v2, Bash ve OpenSSL kullanır. Başlangıç için 2 vCPU, 4 GB RAM ve 50 GB SSD bir planlama tahminidir. Kapasiteyi kurum yüküyle test edin. Sadece statik dosya sunan veya yalnızca PHP destekleyen bir paket bu kurulumu çalıştırmaz. PostgreSQL ve Caddy aynı sunucuda konteyner olarak çalışır. Ayrı veri tabanı hizmeti satın almanız gerekmez.

## İlk kurulum

1. ZIP'i sunucuda çıkarın. Web klasörünü tek başına yüklemeyin. Kaynak klasörünü web kökünün dışında tutun.
2. Deneme kurulumu için kuruma ait bir alt alan adının A kaydını sunucunun adresine yönlendirin. AAAA kaydı varsa IPv6 yönlendirmesini de doğrulayın. Aşağıdaki standart Caddy kurulumu, doğrulanabilir DNS ile 80 ve 443 portlarına erişim varsayar. Kurum içi ağda bunun yerine bilgi işlem ekibinin sertifikasını ve iç DNS adını kullanın. Klinik hizmeti kurum ağı veya yetkili VPN ile sınırlayın.
3. Sunucuda ZIP'ten çıkan dizinde terminali açın. Bağımlılıkları ilk kez indirirken internet gerekir.

```bash
cd Babil-IPC
bash kur.sh
```

4. Alan adı istendiğinde sadece sunucu adını yazın. Örnek olarak ipc.example.org kullanılabilir. Bu örneği gerçek adresinizle değiştirin. Kurulum .env dosyasında rastgele sunucu anahtarı ile PostgreSQL parolası oluşturur. Dosyayı paylaşmayın, şifreli ve erişimi kısıtlı bir yedeğini tutun.
5. İlk yöneticinin adı z94an. Açılan terminalde en az 12 karakterli benzersiz şifreyi iki kez girin. Yazarken karakter görünmez. Hazır parola yoktur. İlk şifre reddedilirse aynı dizinde bash kur.sh komutunu tekrar çalıştırın. Mevcut yönetici şifresi yeniden kurulumla değişmez.
6. HTTPS üzerinden açın. Oturum açtıktan sonra Platforma gir ve Yönetim düğmelerini seçin. Erişim sağlayamazsanız aşağıdaki kontrolleri yapın.

```bash
docker compose ps
docker compose logs --tail=60 app proxy
docker compose exec app python manage.py check --deploy
```

Üretim ayarlarında LOCAL_TEST kullanılmaz. PostgreSQL ve uygulama portları dışarıya açılmaz. Sadece Caddy istemciden trafik alır. Mevcut bir kurum ters vekili varsa port çakışmasını giderin ve HTTPS başlıklarını yalnız güvenilen vekilden kabul edin. Kurum içi sertifikalar için Caddyfile ve volume bağlarını bilgi işlem ekibi uyarlasın. Sertifika uyarılarını geçmeyin.

## Kullanıcı ve yetki yönetimi

- Yönetim → Yeni kullanıcı. Kullanıcı adında 3–32 karakter, İngilizce harf, rakam, nokta, alt çizgi veya kısa çizgi kullanın. Geçici şifreyi kullanıcıya ayrı ve güvenli bir kanaldan verin. İlk girişte şifre değişikliği zorunludur.
- İzin verdiğiniz her modül o modüldeki **tüm birimlerin kayıtlarını okuma ve düzenleme** yetkisini verir. Birime veya yalnız okumaya göre ayrım yoktur. Bir personelin tüm birimleri görmesi uygun değilse o modülü açmayın. Saha viziti seçimi takip iznini de verir. Raporlar yalnızca açık ve yetkili modüllerin verilerini kullanır. Sadece rapor göstermek üzere ayrı bir rol henüz yoktur.
- Yönetim → Kullanıcı adı üzerinden erişim kapatılır, geçici şifre yenilenir veya modüller değiştirilir. Değişiklik eski oturumun bir sonraki sunucu isteğini geçersiz kılar. Ortak bilgisayarda iş bitiminde çıkış yapın.
- Yönetim → Modül ayarları ile menü adları ve açıklamalar üç dilde düzenlenebilir, modüller kullanıcılar için kapatılabilir. Yönetici kapalı modülleri görmeye devam eder. Form alanı ve hesap değişiklikleri için kaynak kod güncellenir.
- Yönetici parolasını sunucudan değiştirmek için aşağıdaki komutu kullanın.

```bash
docker compose exec app python manage.py changepassword z94an
```

## Kayıt ve raporlar

Her formu kendi kaydet düğmesiyle tamamlayın ve üstteki veritabanı onayını bekleyin. Diğer kullanıcıların değişikliklerini görmek için kaydedilmemiş işiniz yokken sayfayı yenileyin. Aynı sürümün üzerine çakışan yazma reddedilir. Bu durumda son değişiklik saklanmamıştır. Yeniden yükleyip kontrol ederek tekrar girin. Farklı kullanıcılar aynı anda yeni kayıt eklerken aynı sıra numarasını seçerse de bu uyarı oluşabilir.

Raporlar saklanan kayıtlardan yeniden hesaplanır. Tarih ve birim filtreleri, 15–14 hakediş dönemi, CSV ve tarayıcıdan PDF yazdırma seçenekleri bulunur. Ayrı imzalı dönem arşivi oluşturulmaz. İndirilmiş raporlar erişim yetkileriyle korunmalıdır. Dosya dışa aktarımı tek başına yedek sayılmaz.

## Yedek, geri yükleme ve güncelleme

```bash
bash yedekle.sh
docker compose exec app python manage.py auditlog
docker compose exec app python manage.py clearsessions
```

Yedek komutu backups altında tarihli bir PostgreSQL dökümü oluşturur, dosya listesini kontrol eder. Otomatik görev oluşturmaz. Günlük planlayın. Yedekleri ve anahtarları kurum politikasına göre ayrı, şifreli alanda saklayın. Örnek cron satırı (tam yolu değiştirin):

```text
15 2 * * * /bin/bash /opt/Babil-IPC/yedekle.sh
```

Geri yüklemeyi ayrı test ortamında, boş ve yeni bir veritabanında doğrulayın. Aşağıdaki örnek mevcut uygulama veritabanını silmez.

```bash
docker compose exec -T db createdb -U ipc ipc_restore
docker compose exec -T db pg_restore -U ipc -d ipc_restore --exit-on-error --no-owner < backups/DOSYA.dump
docker compose exec -T db psql -U ipc -d ipc_restore -c 'SELECT module,count(*) FROM registry_record GROUP BY module;'
```

Canlı geri dönüş işlemlerini bakım penceresinde yetkili ekip yönetsin. Sunucuyu güncellemeden önce yedek alın, .env dosyasını ve kalıcı volume'leri koruyun. docker compose down -v komutu kalıcı verileri siler, kullanmayın.

## Kapsam ve kabul kontrolü

- İlk geçişte eski tarayıcı oturumları, eski şifreler ve önceki sistemin kullanıcıları aktarılmaz. Yeni veritabanı boş başlar.
- Önce hayalî kayıtlarla rol sınırlarını, hastane formlarını, gösterge pay ve paydalarını, sunucu yeniden başlatmasını, HTTPS'i ve yedekten dönüşü test edin. Kurumun sağlık verisi, bilgi güvenliği, erişim ve saklama gereklilikleri doğrulanmadan gerçek kişisel veri girmeyin.
- Klinik kararları yetkili ekip doğrular. Sistem tanı koymaz, steril yük serbest bırakmaz, otomatik dış bildirim veya acil alarm göndermez. Kodlanmış kayıtlar da korunmalıdır.
- Sistem izinli modüllerin tüm kayıtlarını oturum başında yükler. Yük ve eşzamanlı kullanım testleri gerekir. Veriler PostgreSQL içinde modül ve kayıt bazlı JSON alanlarında tutulur. Cihaz günleri birim ve ay bazında saklanır. İstemci tarafındaki tüm klinik kurallar sunucuda tekrar doğrulanmaz.
- İşlem günlüğü giriş, toplu modül okuma, yazma, hesap ve ayar işlemlerini izler. Her kayıt görüntülemesini veya eski alan değerlerini saklamaz. MFA, disk şifreleme ve kurum çapında ağ kontrolleri pakete dahil değildir.
- Bu sürüm bağımsız bir web uygulamasıdır. Hastane otomasyonuna, hasta sistemine, laboratuvar cihazlarına ya da HBYS'ye otomatik veri bağlantısı yoktur.

## Geliştirici kontrolü

Python 3.12 ortamında bağımlılıklar requirements.txt içindedir. portal sunucu yapılandırması, registry veri modeli ve API, web üç dilli arayüzdür. Yalnızca kendi bilgisayarınızda, test verileriyle hızlı deneme için:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export LOCAL_TEST=1
export SECRET_KEY=$(openssl rand -hex 48)
python manage.py migrate
python manage.py owner
python manage.py test
python manage.py runserver 127.0.0.1:8000
```

Yerel tarayıcı adresi http://127.0.0.1:8000/ olur. Bu ayarlar PostgreSQL değişkenleri yoksa ayrı bir SQLite dosyası kullanır ve sadece yerel test içindir. Docker kurulumuna otomatik veri taşımaz.

Alan adının alt alanlarını ve kurum politikasını bilmediğimiz için HSTS alt alan kapsamı ve ön yükleme açılmadı. Django dağıtım kontrolü W005 ve W021 uyarısı verir. Kurum HTTPS yapılandırmasına göre değerlendirin.
