<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ $queryCode !== '' ? 'Verifikasi ' . $queryCode . ' | Smart Tes IQ' : 'Verifikasi Sertifikat IQ PRO | Smart Tes IQ' }}</title>
    <meta name="description" content="Portal verifikasi keaslian Sertifikat Hasil Tes IQ Komprehensif PRO Smart Tes IQ.">
    <style>
        :root {
            --bg-parchment: #F5F2EB;
            --surface: #FFFFFF;
            --ink-navy: #0B2447;
            --ink-muted: #4A5568;
            --gold: #9A6B1E;
            --gold-soft: #F7F1E3;
            --rule: #D8D0C3;
            --verified: #14532D;
            --verified-bg: #ECFDF5;
            --danger: #7F1D1D;
            --danger-bg: #FEF2F2;
        }

        *, *::before, *::after {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            background-color: var(--bg-parchment);
            color: var(--ink-navy);
            line-height: 1.55;
            -webkit-font-smoothing: antialiased;
        }

        .skip-link {
            position: absolute;
            inset-inline-start: -9999px;
            top: 0;
            background: var(--ink-navy);
            color: #FFFFFF;
            padding: 0.75rem 1.25rem;
            z-index: 100;
            text-decoration: none;
            font-weight: 600;
        }

        .skip-link:focus {
            inset-inline-start: 1rem;
            top: 1rem;
        }

        :focus-visible {
            outline: 3px solid #1D4ED8;
            outline-offset: 2px;
        }

        .site-header {
            background-color: var(--ink-navy);
            color: #FFFFFF;
            border-bottom: 3px solid var(--gold);
        }

        .header-inner {
            max-width: 920px;
            margin: 0 auto;
            padding: 1.15rem 1.25rem;
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 0.75rem;
        }

        .brand {
            display: flex;
            flex-direction: row;
            align-items: center;
            gap: 0.75rem;
            text-decoration: none;
            color: #FFFFFF;
        }

        .brand-emblem {
            width: 42px;
            height: 42px;
            border-radius: 50%;
            background: radial-gradient(circle at 30% 30%, #0D47A1 0%, #0A1D37 100%);
            border: 1.5px solid #B68D40;
            overflow: hidden;
            flex-shrink: 0;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

        .brand-text {
            display: flex;
            flex-direction: column;
        }

        .brand-kicker {
            font-size: 0.7rem;
            letter-spacing: 0.18em;
            text-transform: uppercase;
            color: #E5C17B;
            font-weight: 700;
        }

        .brand-name {
            font-size: 1.125rem;
            font-weight: 800;
            letter-spacing: 0.02em;
        }

        .header-nav a {
            color: #E2E8F0;
            text-decoration: none;
            font-size: 0.875rem;
            font-weight: 600;
            padding: 0.5rem 0.75rem;
            border: 1px solid rgba(255, 255, 255, 0.22);
            border-radius: 2px;
            display: inline-block;
            min-height: 44px;
            line-height: 1.65;
        }

        .header-nav a:hover {
            background-color: rgba(255, 255, 255, 0.1);
            color: #FFFFFF;
        }

        main {
            max-width: 920px;
            margin: 0 auto;
            padding: 2rem 1.25rem 3.5rem;
        }

        .page-intro {
            margin-bottom: 1.75rem;
            border-bottom: 1px solid var(--rule);
            padding-bottom: 1.25rem;
        }

        h1 {
            margin: 0 0 0.4rem;
            font-size: clamp(1.5rem, 3vw, 2rem);
            font-weight: 800;
            letter-spacing: -0.01em;
            color: var(--ink-navy);
        }

        .subtitle {
            margin: 0;
            color: var(--ink-muted);
            font-size: 0.95rem;
        }

        .search-panel {
            background: var(--surface);
            border: 1px solid var(--rule);
            border-top: 3px solid var(--ink-navy);
            border-radius: 2px;
            padding: 1.5rem;
            margin-bottom: 2rem;
        }

        .search-form {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
        }

        .form-label {
            font-weight: 700;
            font-size: 0.875rem;
            color: var(--ink-navy);
            letter-spacing: 0.02em;
        }

        .form-hint {
            font-size: 0.825rem;
            color: var(--ink-muted);
            margin: 0;
        }

        .input-row {
            display: flex;
            flex-wrap: wrap;
            gap: 0.75rem;
            align-items: stretch;
        }

        .code-input {
            flex: 1 1 260px;
            font: inherit;
            font-size: 1rem;
            font-weight: 700;
            letter-spacing: 0.06em;
            text-transform: uppercase;
            padding: 0.75rem 1rem;
            min-height: 48px;
            border: 1px solid #8A8175;
            border-radius: 2px;
            background: #FFFFFF;
            color: var(--ink-navy);
        }

        .submit-btn {
            font: inherit;
            font-size: 0.9rem;
            font-weight: 700;
            letter-spacing: 0.08em;
            text-transform: uppercase;
            padding: 0.75rem 1.75rem;
            min-height: 48px;
            background-color: var(--ink-navy);
            color: #FFFFFF;
            border: 1px solid var(--ink-navy);
            border-radius: 2px;
            cursor: pointer;
        }

        .submit-btn:hover {
            background-color: #163A6B;
        }

        .credential-sheet {
            position: relative;
            background: var(--surface);
            border: 2px solid var(--ink-navy);
            border-radius: 2px;
            padding: 0.35rem;
            overflow: hidden;
        }

        .credential-inner {
            border: 1px solid var(--gold);
            padding: 2rem 1.75rem;
            position: relative;
            z-index: 1;
            background-image: repeating-linear-gradient(
                -30deg,
                rgba(11, 36, 71, 0.022) 0px,
                rgba(11, 36, 71, 0.022) 1px,
                transparent 1px,
                transparent 28px
            );
        }

        .status-banner {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 1rem;
            padding: 1rem 1.25rem;
            border: 1px solid var(--verified);
            background-color: var(--verified-bg);
            margin-bottom: 1.75rem;
        }

        .status-left {
            display: flex;
            align-items: center;
            gap: 0.85rem;
        }

        .status-title {
            font-size: 0.95rem;
            font-weight: 800;
            letter-spacing: 0.1em;
            text-transform: uppercase;
            color: var(--verified);
            margin: 0;
        }

        .status-sub {
            font-size: 0.825rem;
            color: #166534;
            margin: 0.1rem 0 0;
        }

        .cert-code-tag {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 0.95rem;
            font-weight: 700;
            color: var(--ink-navy);
            background: #FFFFFF;
            border: 1px solid var(--rule);
            padding: 0.4rem 0.75rem;
        }

        .meta-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
            gap: 1px;
            background: var(--rule);
            border: 1px solid var(--rule);
            margin-bottom: 1.75rem;
        }

        .meta-cell {
            background: #FFFFFF;
            padding: 1rem 1.15rem;
        }

        .meta-label {
            font-size: 0.72rem;
            text-transform: uppercase;
            letter-spacing: 0.12em;
            color: var(--ink-muted);
            font-weight: 700;
            margin-bottom: 0.3rem;
        }

        .meta-value {
            font-size: 1.05rem;
            font-weight: 800;
            color: var(--ink-navy);
            word-break: break-word;
        }

        .meta-value-iq {
            font-size: 1.6rem;
            color: var(--ink-navy);
        }

        .meta-value-cat {
            color: var(--gold);
        }

        h2 {
            font-size: 1rem;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            color: var(--ink-navy);
            margin: 0 0 0.85rem;
        }

        .module-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 1.5rem;
            border: 1px solid var(--rule);
        }

        .module-table caption {
            text-align: left;
            font-size: 0.825rem;
            color: var(--ink-muted);
            margin-bottom: 0.5rem;
        }

        .module-table th,
        .module-table td {
            padding: 0.8rem 0.9rem;
            border-bottom: 1px solid var(--rule);
            text-align: left;
            font-size: 0.9rem;
        }

        .module-table th {
            background-color: #F8FAFC;
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 0.08em;
            color: var(--ink-muted);
            font-weight: 700;
        }

        .module-bar-track {
            width: 100%;
            min-width: 90px;
            height: 8px;
            background: #E2E8F0;
            overflow: hidden;
        }

        .module-bar-fill {
            height: 100%;
            background: var(--ink-navy);
        }

        .disclaimer-box {
            border-top: 1px solid var(--rule);
            padding-top: 1rem;
            font-size: 0.82rem;
            color: var(--ink-muted);
        }

        .not-found-box {
            background: var(--danger-bg);
            border: 1px solid #FCA5A5;
            border-left: 4px solid var(--danger);
            padding: 1.5rem;
            border-radius: 2px;
        }

        .not-found-title {
            margin: 0 0 0.4rem;
            font-size: 1.05rem;
            font-weight: 800;
            color: var(--danger);
            letter-spacing: 0.04em;
            text-transform: uppercase;
        }

        .not-found-box p {
            margin: 0;
            color: #7F1D1D;
            font-size: 0.92rem;
        }

        .site-footer {
            max-width: 920px;
            margin: 0 auto;
            padding: 1.5rem 1.25rem 2.5rem;
            border-top: 1px solid var(--rule);
            font-size: 0.82rem;
            color: var(--ink-muted);
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            gap: 0.5rem;
        }

        @media (max-width: 600px) {
            .credential-inner {
                padding: 1.35rem 1rem;
            }
            .module-table th:nth-child(3),
            .module-table td:nth-child(3) {
                display: none;
            }
        }
    </style>
</head>
<body>
    <a href="#main-content" class="skip-link">Lewati ke konten utama</a>

    <header class="site-header">
        <div class="header-inner">
            <a class="brand" href="/">
                <span class="brand-emblem" aria-hidden="true">
                    <img src="/public/logo-smart-tes-iq.png" alt="" width="42" height="42" style="width:100%;height:100%;object-fit:contain;transform:scale(1.75);">
                </span>
                <span class="brand-text">
                    <span class="brand-kicker">Official Credential Registry</span>
                    <span class="brand-name">Smart Tes IQ</span>
                </span>
            </a>
            <nav class="header-nav" aria-label="Navigasi utama">
                <a href="/">Beranda Aplikasi</a>
            </nav>
        </div>
    </header>

    <main id="main-content" tabindex="-1">
        <div class="page-intro">
            <h1>Verifikasi Sertifikat Tes IQ Komprehensif PRO</h1>
            <p class="subtitle">Pindai QR Code pada sertifikat atau masukkan kode sertifikat untuk memastikan keaslian dokumen digital secara langsung dari basis data server.</p>
        </div>

        <section class="search-panel" aria-labelledby="search-heading">
            <h2 id="search-heading">Periksa Kode Sertifikat</h2>
            <search>
                <form class="search-form" action="/verify" method="GET">
                    <label class="form-label" for="cert-code">Nomor / Kode Sertifikat <span aria-hidden="true">*</span></label>
                    <p id="cert-code-help" class="form-hint">Contoh format: STIQ-261214-8K4MP</p>
                    <div class="input-row">
                        <input
                            class="code-input"
                            type="text"
                            id="cert-code"
                            name="code"
                            value="{{ $queryCode }}"
                            required
                            maxlength="32"
                            autocorrect="off"
                            autocapitalize="characters"
                            spellcheck="false"
                            enterkeyhint="search"
                            aria-describedby="cert-code-help"
                            placeholder="STIQ-XXXXXX-XXXXX"
                        >
                        <button class="submit-btn" type="submit">Verifikasi</button>
                    </div>
                </form>
            </search>
        </section>

        @if ($queryCode !== '')
            <div role="status" aria-live="polite">
                @if ($certificate !== null)
                    <article class="credential-sheet" aria-label="Hasil Verifikasi Sertifikat">
                        <div class="credential-inner">
                            <div class="status-banner">
                                <div class="status-left">
                                    <svg width="34" height="34" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                        <circle cx="12" cy="12" r="10" stroke="#14532D" stroke-width="2" fill="#FFFFFF"/>
                                        <path d="M8 12.5L10.7 15.2L16.5 9.2" stroke="#14532D" stroke-width="2.2" stroke-linecap="square"/>
                                    </svg>
                                    <div>
                                        <p class="status-title">Sertifikat Terverifikasi Resmi</p>
                                        <p class="status-sub">Dokumen terdaftar dan cocok dengan arsip server Smart Tes IQ.</p>
                                    </div>
                                </div>
                                <span class="cert-code-tag">{{ $certificate->cert_code }}</span>
                            </div>

                            <div class="meta-grid">
                                <div class="meta-cell">
                                    <div class="meta-label">Nama Peserta</div>
                                    <div class="meta-value">{{ $certificate->participant_name }}</div>
                                </div>
                                <div class="meta-cell">
                                    <div class="meta-label">Skor IQ Kognitif</div>
                                    <div class="meta-value meta-value-iq">{{ $certificate->iq_score }}</div>
                                </div>
                                <div class="meta-cell">
                                    <div class="meta-label">Klasifikasi</div>
                                    <div class="meta-value meta-value-cat">{{ strtoupper($certificate->iq_category) }}</div>
                                </div>
                                <div class="meta-cell">
                                    <div class="meta-label">Tanggal Tes</div>
                                    <div class="meta-value">{{ $certificate->tested_at?->timezone('Asia/Jakarta')->format('d M Y, H:i') }} WIB</div>
                                </div>
                                @if ($certificate->total_questions > 0)
                                    @php
                                        $accPct = (int) round(($certificate->total_correct / $certificate->total_questions) * 100);
                                    @endphp
                                    <div class="meta-cell">
                                        <div class="meta-label">Akurasi Jawaban</div>
                                        <div class="meta-value">{{ $certificate->total_correct }} / {{ $certificate->total_questions }} ({{ $accPct }}%)</div>
                                    </div>
                                @endif
                            </div>

                            @if (is_array($certificate->module_scores) && count($certificate->module_scores) > 0)
                                <h2>Rincian Skor 5 Modul Kognitif</h2>
                                <table class="module-table">
                                    <caption>Distribusi ketepatan jawaban per modul dalam Tes IQ Komprehensif PRO.</caption>
                                    <thead>
                                        <tr>
                                            <th scope="col">Modul Kognitif</th>
                                            <th scope="col">Skor</th>
                                            <th scope="col">Capaian</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        @foreach ($certificate->module_scores as $mod)
                                            @php
                                                $mScore = (int) ($mod['score'] ?? 0);
                                                $mTotal = (int) ($mod['total'] ?? 0);
                                                $mPct = $mTotal > 0 ? min(100, max(0, (int) round(($mScore / $mTotal) * 100))) : 0;
                                            @endphp
                                            <tr>
                                                <td><strong>{{ $mod['name'] ?? '-' }}</strong></td>
                                                <td>{{ $mTotal > 0 ? $mScore . ' / ' . $mTotal . ' (' . $mPct . '%)' : '-' }}</td>
                                                <td>
                                                    <div class="module-bar-track" aria-hidden="true">
                                                        <div class="module-bar-fill" style="width: {{ $mPct }}%;"></div>
                                                    </div>
                                                </td>
                                            </tr>
                                        @endforeach
                                    </tbody>
                                </table>
                            @endif

                            <div class="disclaimer-box">
                                Diverifikasi pada {{ $checkedAt->timezone('Asia/Jakarta')->format('d M Y, H:i:s') }} WIB. Sertifikat ini diterbitkan secara elektronik dengan QR Code sebagai kredensial resmi pengganti tanda tangan basah untuk keperluan edukasi dan pengembangan diri.
                            </div>
                        </div>
                    </article>
                @else
                    <div class="not-found-box">
                        <h2 class="not-found-title">Sertifikat Tidak Ditemukan</h2>
                        <p>Kode sertifikat <strong>{{ $queryCode }}</strong> tidak tercatat pada sistem kami. Pastikan penulisan kode sudah benar atau pindai ulang QR Code langsung dari dokumen PDF/PNG asli.</p>
                    </div>
                @endif
            </div>
        @endif
    </main>

    <footer class="site-footer">
        <span>Smart Tes IQ Digital Credential System</span>
        <span>&copy; {{ date('Y') }} Cellanoma Digital</span>
    </footer>
</body>
</html>
