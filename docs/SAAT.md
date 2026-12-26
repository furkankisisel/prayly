# Saat uygulaması (Wear OS)

Saatin kendi uygulaması var: `android/wear`. **Telefon APK'sını saate kurma**; o saat ekranına göre yapılmadı ve saat kutucuğu içermez.

## Kurulum

Telefondaki ve saatteki uygulama aynı bilgisayardan derlenmeli. Farklı anahtarla imzalanırlarsa birbirlerini görmezler.

1. Derle:

   ```powershell
   flutter build apk --release --target-platform android-arm64 --dart-define-from-file=companion.env.json
   cd android; .\gradlew :wear:assembleRelease; cd ..
   ```

   Windows kullanıcı adında Türkçe harf varsa ve Gradle "Unable to establish loopback connection" derse önce:

   ```powershell
   New-Item -ItemType Directory -Force build\jtmp | Out-Null; $env:JAVA_TOOL_OPTIONS = "-Djdk.net.unixdomain.tmpdir=$PWD\build\jtmp"
   ```

2. `adb devices` ile iki cihazın kimliğini bul, sonra kur:

   ```powershell
   adb -s TELEFON install -r build\app\outputs\flutter-apk\app-release.apk
   ```
   ```powershell
   adb -s SAAT install -r build\wear\outputs\apk\release\wear-release.apk
   ```

3. Telefonda Prayly'yi bir kez aç. Vakitler saate kendiliğinden gider. Saat 30 günlük vakti saklar ve bu sürede telefonsuz da çalışır.

## Kutucuğu ekleme (Galaxy Watch)

Saat yüzünde sola kaydır, en sona git, **+ Kutucuk ekle** de ve **Prayly · Namaz vakitleri**'ni seç. Başa almak için bir kutucuğa basılı tutup sürükle.

Sonraki vakti saat yüzünde de gösterebilirsin: saat yüzüne basılı tut, **Özelleştir**, bir bileşene dokun, **Prayly · Sonraki vakit**.

## Kıble

Saatte "Kıble" ayrı bir uygulama olarak da görünür; istersen yan tuşa atayabilirsin. Saati yere paralel tut. "Bileğinle 8 çiz" yazarsa pusula kalibrasyon istiyordur. Mıknatıslı kayışlar yönü saptırır.
