# "Birlikte gidelim" sunucusu

Tanıdığını davet etmek için sunucu gerekmez. Aynı camiye giden **yeni kişilerle** buluşmak için herkesin planını tutan ortak bir sunucu gerekir. Uygulama bunun için Supabase kullanır; sunucu bağlanana kadar bu bölüm kapalıdır.

1. [supabase.com](https://supabase.com) üzerinde bir proje aç.
2. SQL Editor'de [`supabase/companion.sql`](../supabase/companion.sql) dosyasını bir kez çalıştır.
3. Authentication > Sign In / Providers altında **Anonymous sign-ins** seçeneğini aç.
4. Proje kökünde `companion.env.json` dosyası oluştur (git'e girmez):

   ```json
   {"SUPABASE_URL": "https://PROJE.supabase.co", "SUPABASE_ANON_KEY": "publishable anahtar"}
   ```

   ve her derlemede onu ver. Vermezsen bu bölüm kapalı olur:

   ```powershell
   flutter build apk --release --target-platform android-arm64 --dart-define-from-file=companion.env.json
   ```

`service_role` anahtarını uygulamaya koyma.

## Güvenlik kuralları

- Planlar yalnızca aynı gruba (erkekler / kadınlar) görünür; bölüm 18 yaş üstü içindir.
- Buluşma yeri caminin kapısı, şadırvanı ya da avlusudur; ev adresi yazılamaz.
- Serbest mesaj yoktur, hazır işaretler vardır ("yoldayım", "5 dk gecikirim").
- Sunucuya yaklaşık 1 km hassasiyetinde konum gider.
- Şikâyet edilen kişi anında engellenir. Şikâyetleri sen incelemelisin; yayına açmadan önce bir gizlilik metni de gerekir.
