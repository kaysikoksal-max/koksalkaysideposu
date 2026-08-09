# Stok-Satış Paneli'ne Dispatch ile Komut Verme — Kurulum

Amaç: `stoksatis` panelini Claude Code on the web (Dispatch) üzerinden yönetebilmek —
telefondan/webden iş ver, Claude kodu değiştirsin, sonuç canlıya çıksın.

## Şu anki durum (2026-08-09 tespiti)

| Ne | Durum |
|---|---|
| Vercel projesi | `stoksatis` · takım `kaysikoksal-3286s-projects` |
| Prod adres | `stoksatis.vercel.app` (HTTP Basic auth: "Stok-Satis Paneli") |
| Framework | Next.js · Node 24.x · turbopack |
| Deploy kaynağı | **`cli`** — yani `npx vercel --prod` ile, yerel makineden |
| GitHub'daki kaynak | **YOK** — kod yalnızca senin Mac'inde |

**Engel bu:** Dispatch bir GitHub reposunu klonlayarak çalışır. Kod GitHub'da olmadığı için
dispatch edilecek bir şey yok. Aşağıdaki 3 adım bunu çözer.

---

## Adım 1 — Kaynağı GitHub'a çıkar (senin Mac'inde, 1 kez)

Bunu ben yapamam: uzak container'da çalışıyorum, yerel diskine erişimim yok.

Panelin kaynak klasöründe (`package.json`'ın olduğu yer):

```bash
cd ~/stoksatis            # gerçek yolu kendine göre düzelt

# Zaten git repo mu?
git status || git init -b main

# Sırlar sızmasın — commit'ten ÖNCE kontrol et
cat .gitignore | grep -E '\.env' || echo -e '.env\n.env*.local\n.vercel\nnode_modules\n.next' >> .gitignore
git rm -r --cached .env .env.local .vercel 2>/dev/null || true

git add -A && git commit -m "Stok-Satis paneli: ilk GitHub aktarimi"
```

Sonra GitHub'da **`stoksatis`** adında yeni bir private repo aç ve bas:

```bash
git remote add origin https://github.com/kaysikoksal-max/stoksatis.git
git push -u origin main
```

> **Neden yeni repo, neden bu repo (`koksalkaysideposu`) değil?**
> Bu reponun kendi bağımsız geçmişi var; panelin geçmişiyle birleşmez, üstüne basmak için
> `--force` gerekir ve dağınık olur. Panele ait ayrı repo hem temiz hem de Vercel'e
> bağlaması kolay. Yine de bu repoya basmak istersen: `git push -u origin main --force`.

## Adım 2 — Vercel'i GitHub'a bağla (push = deploy)

Şu an deploy `cli` kaynaklı; yani Dispatch'te Claude kodu push etse bile **canlıya çıkmaz**
(bulut oturumunun Vercel CLI oturumu yok). Bunu bir kez bağlarsan döngü kapanır:

Vercel → `stoksatis` projesi → **Settings → Git → Connect Git Repository** → `kaysikoksal-max/stoksatis`, production branch `main`.

Bundan sonra `git push origin main` = prod deploy. (npsiptwmc'de zaten böyle çalışıyor.)

## Adım 3 — Oturum başlangıç hook'u

Bu repodaki `.claude/` klasörünü panelin reposuna kopyala:

```bash
cp -r ~/koksalkaysideposu/.claude ~/stoksatis/
cd ~/stoksatis && git add .claude && git commit -m "Dispatch: oturum baslangic hook'u" && git push
```

Hook her uzak oturumda `npm install` çalıştırır; böylece Claude build/lint/test yapabilir.
Yalnızca uzak ortamda çalışır (`CLAUDE_CODE_REMOTE`), yerel `claude` kullanımını etkilemez.

---

## Kurulum sonrası: nasıl komut verirsin

Claude Code on the web / mobil → repo olarak `stoksatis` seç → işi yaz. Örnek:

- "Kayıp sayfasında erime odağı tablosuna marka filtresi ekle."
- "Bölge ısı tablosunda mağaza kutucukları küçük ekranda taşıyor, düzelt."

Claude branch açar, değişikliği yapar, push eder → Vercel prod'a alır.

## Dikkat

- **Basic auth**: panel korumalı. Bulut oturumunun paneli canlı görmesi gerekirse
  kullanıcı/parolayı Vercel'de environment variable olarak tut, sohbete yapıştırma.
- **Veritabanı**: bağlantı dizesi (Neon/Postgres vb.) yalnız Vercel env'de dursun.
  Repoya `.env` commit'leme — Adım 1'deki `.gitignore` kontrolü tam da bunun için.
- **Yerel ile çakışma**: GitHub bağlandıktan sonra Mac'te çalışmaya devam edeceksen,
  işe başlamadan `git pull` alışkanlığı edin — Dispatch de aynı branch'e yazıyor olacak.
