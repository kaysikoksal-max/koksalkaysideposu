# koksalkaysideposu

Kurulum ve işletim notlarının deposu.

## Stok-Satış Paneli → Dispatch bağlantısı

`stoksatis` panelini Claude Code on the web (Dispatch) üzerinden yönetmek için
kurulum adımları: **[DISPATCH-KURULUM.md](DISPATCH-KURULUM.md)**

Özet engel: panelin kaynağı GitHub'da değil, Vercel'e CLI ile deploy ediliyor.
Dispatch repo klonlayarak çalıştığı için önce kaynağın GitHub'a çıkması gerekiyor.

## `.claude/`

Uzak oturumlarda `npm install` çalıştıran SessionStart hook'u. Next.js projelerine
olduğu gibi kopyalanabilir; yalnız uzak ortamda (`CLAUDE_CODE_REMOTE=true`) devreye girer.
