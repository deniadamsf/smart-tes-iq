<?php

namespace App\Http\Controllers;

use App\Models\DailyAttempt;
use App\Models\DailyWinner;
use App\Models\User;
use App\Models\UserIqScore;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

/**
 * Papan peringkat.
 *
 * Dua aturan yang menentukan bentuk seluruh kelas ini:
 *
 * 1. NAMA. Setiap peserta yang punya skor DIPAJANG. Yang dipakai adalah
 *    `display_name` pilihan user sendiri; kalau belum diisi, dipakai
 *    `users.name` (nama akun Google) sebagai nama sementara. Papan yang
 *    hampir kosong membuat user langsung kehilangan minat, dan nama
 *    pilihan sendiri tidak akan pernah terisi kalau papannya sepi sejak
 *    awal. Response menandai keadaan ini lewat `nama_otomatis`, supaya
 *    aplikasi bisa mengajak user mengganti namanya.
 *
 *    Konsekuensinya kebijakan privasi HARUS menyebut bahwa nama akun
 *    Google dipakai sampai user memilih nama sendiri. Jangan ubah
 *    perilaku di sini tanpa ikut memperbarui privacy.html dan
 *    `privacy_content` di assets/lang.
 *
 *    Karena tampil jadi perilaku bawaan, jalan keluarnya wajib ada di
 *    dalam aplikasi: kolom `users.sembunyi_dari_papan`. User yang
 *    menyalakannya hilang dari daftar DAN dari hitungan peserta, supaya
 *    nomor peringkat orang lain tidak melompat.
 *
 * 2. ANGKA IQ. Skor IQ hanya dikirim untuk BARIS MILIK USER SENDIRI.
 *    Baris orang lain tidak membawa angkanya sama sekali — bukan sekadar
 *    disembunyikan di UI, memang tidak ada di response, supaya tidak bisa
 *    dipanen lewat endpoint langsung. Urutan peringkat tetap memakai skor
 *    itu, hanya angkanya yang tidak dibagikan.
 */
class LeaderboardController extends Controller
{
    private const TZ = 'Asia/Jakarta';

    private const TOP_DAILY = 20;

    private const TOP_CHAMPIONS = 50;

    private const TOP_REGULER = 100;

    private const TOP_PRO = 50;

    private const TOP_GAMES = 50;

    private const KUNCI_GAME_ASAH_OTAK = [
        'anagram',
        'stroop',
        'math_rush',
        'memory_match',
        'sudoku',
    ];

    /** Batas kewarasan rekor per game agar konsisten dengan SyncController. */
    private const REKOR_GAME_MAKS = 100000;

    /** Sama dengan batas kolom `users.display_name`. */
    private const MAKS_NAMA = 24;

    private function today(): string
    {
        return Carbon::now(self::TZ)->toDateString();
    }

    /**
     * Nama yang dipajang di papan.
     *
     * Nama pilihan user menang. Kalau kosong, nama akun Google dipakai apa
     * adanya seperti yang sudah user lihat di layar profil — hanya
     * dibersihkan dari karakter kendali dan dipotong ke panjang kolom,
     * supaya satu nama panjang tidak merusak tata letak baris.
     */
    private static function namaPapan(?string $pilihan, ?string $namaAkun): string
    {
        $nama = trim((string) $pilihan);
        if ($nama !== '') {
            return $nama;
        }

        $nama = preg_replace('/[\p{C}]+/u', '', (string) $namaAkun) ?? '';
        $nama = trim(preg_replace('/\s{2,}/u', ' ', $nama) ?? '');

        if ($nama === '') {
            return 'Peserta';
        }

        if (mb_strlen($nama) > self::MAKS_NAMA) {
            $nama = rtrim(mb_substr($nama, 0, self::MAKS_NAMA - 1)).'…';
        }

        return $nama;
    }

    /** True selama user belum memilih nama tampilan sendiri. */
    private static function pakaiNamaAkun(?string $displayName): bool
    {
        return trim((string) $displayName) === '';
    }

    // =====================================================================
    // GET /api/leaderboard/daily
    // =====================================================================
    public function daily(Request $request): JsonResponse
    {
        $user = $request->user();
        // Tanggal SELALU dari server. Kalau client boleh menentukan tanggal,
        // papan peringkat bisa dilihat/dimanipulasi lintas hari.
        $date = $this->today();

        // Semua peserta yang sudah SELESAI dan bersedia tampil, sudah punya
        // nama pilihan sendiri atau belum.
        $top = DailyAttempt::query()
            ->join('users', 'users.id', '=', 'daily_attempts.user_id')
            ->where('daily_attempts.challenge_date', $date)
            ->whereNotNull('daily_attempts.submitted_at')
            ->where('users.sembunyi_dari_papan', false)
            ->orderByDesc('daily_attempts.correct')
            ->orderBy('daily_attempts.duration_ms')
            ->limit(self::TOP_DAILY)
            ->get([
                'users.display_name',
                'users.name as nama_akun',
                'daily_attempts.correct',
                'daily_attempts.total',
                'daily_attempts.duration_ms',
                'daily_attempts.iq_harian',
                'daily_attempts.user_id',
            ]);

        $mine = DailyAttempt::query()
            ->where('user_id', $user->id)
            ->where('challenge_date', $date)
            ->whereNotNull('submitted_at')
            ->first();

        return response()->json([
            'status' => 'ok',
            // Papan harian dinilai SERVER, jadi angkanya tidak bisa dipalsukan.
            'terverifikasi' => true,
            'challenge_date' => $date,
            'participants' => DailyAttempt::participantsOn($date),
            'display_name' => $user->display_name,
            'nama_tampil' => self::namaPapan($user->display_name, $user->name),
            'nama_otomatis' => self::pakaiNamaAkun($user->display_name),
            'sembunyi' => (bool) $user->sembunyi_dari_papan,
            'top' => $top->values()->map(function ($r, $i) use ($user) {
                $saya = (int) $r->user_id === (int) $user->id;

                return [
                    'rank' => $i + 1,
                    'display_name' => self::namaPapan($r->display_name, $r->nama_akun),
                    'correct' => $r->correct,
                    'total' => $r->total,
                    'duration_ms' => $r->duration_ms,
                    // Angka IQ hanya untuk pemiliknya. Lihat aturan 2 di atas.
                    'iq_harian' => $saya ? $r->iq_harian : null,
                    'saya' => $saya,
                ];
            })->all(),
            // Selalu sertakan peringkat sendiri walau di urutan 300.
            // Tanpa ini hampir semua user melihat papan yang tidak ada
            // dirinya dan langsung kehilangan minat.
            'me' => $mine === null ? null : [
                'rank' => $mine->rank(),
                'correct' => $mine->correct,
                'total' => $mine->total,
                'duration_ms' => $mine->duration_ms,
                'iq_harian' => $mine->iq_harian,
            ],
        ]);
    }

    // =====================================================================
    // POST /api/leaderboard/display-name
    // =====================================================================
    public function setDisplayName(Request $request): JsonResponse
    {
        $user = $request->user();
        $raw = (string) $request->input('display_name', '');

        // Buang karakter kendali dan spasi berlebih sebelum divalidasi.
        $name = trim(preg_replace('/[\p{C}]+/u', '', $raw) ?? '');
        $name = preg_replace('/\s{2,}/u', ' ', $name) ?? '';

        $v = validator(
            ['display_name' => $name],
            [
                'display_name' => [
                    'required', 'string', 'min:3', 'max:'.self::MAKS_NAMA,
                    'regex:/^[\p{L}\p{N} ._-]+$/u',
                    Rule::unique('users', 'display_name')->ignore($user->id),
                ],
            ],
            [
                'display_name.unique' => 'Nama itu sudah dipakai orang lain. Coba nama lain.',
                'display_name.regex' => 'Hanya huruf, angka, spasi, titik, garis bawah, dan strip.',
                'display_name.min' => 'Nama tampilan minimal 3 karakter.',
                'display_name.max' => 'Nama tampilan maksimal '.self::MAKS_NAMA.' karakter.',
            ]
        );

        if ($v->fails()) {
            return response()->json([
                'status' => 'tidak_valid',
                'message' => $v->errors()->first('display_name'),
            ], 422);
        }

        // Update SATU kolom saja. Sengaja tidak memakai save() pada model
        // yang sudah dimuat, supaya tidak ada kolom lain yang ikut tertulis.
        DB::table('users')->where('id', $user->id)->update(['display_name' => $name]);

        return response()->json([
            'status' => 'ok',
            'display_name' => $name,
            'nama_tampil' => $name,
            'nama_otomatis' => false,
        ]);
    }

    // =====================================================================
    // POST /api/leaderboard/sembunyi
    // =====================================================================

    /**
     * Nyalakan/matikan "sembunyikan saya dari papan peringkat".
     *
     * User diambil dari token, tidak pernah dari body — kalau tidak, siapa
     * pun bisa menyembunyikan lawannya dari papan.
     *
     * Nama tampilan sengaja TIDAK dihapus saat user menyembunyikan diri.
     * Kalau dihapus, nama pilihannya bisa direbut orang lain selama dia
     * bersembunyi, dan dia tidak bisa mendapatkannya kembali.
     */
    public function setSembunyi(Request $request): JsonResponse
    {
        $user = $request->user();

        $v = validator($request->all(), ['sembunyi' => ['required', 'boolean']]);

        if ($v->fails()) {
            return response()->json([
                'status' => 'tidak_valid',
                'message' => 'Nilai sembunyi harus true atau false.',
            ], 422);
        }

        $sembunyi = $request->boolean('sembunyi');

        DB::table('users')->where('id', $user->id)->update(['sembunyi_dari_papan' => $sembunyi]);

        return response()->json([
            'status' => 'ok',
            'sembunyi' => $sembunyi,
        ]);
    }

    // =====================================================================
    // GET /api/leaderboard/reguler  |  GET /api/leaderboard/pro
    // =====================================================================

    public function reguler(Request $request): JsonResponse
    {
        return $this->papanIq($request, 'iq_reguler', self::TOP_REGULER);
    }

    public function pro(Request $request): JsonResponse
    {
        return $this->papanIq($request, 'iq_pro', self::TOP_PRO);
    }

    /**
     * Papan peringkat berbasis skor IQ yang sudah dihitung di muka.
     *
     * PERINGATAN KEJUJURAN: berbeda dengan papan harian, skor di sini
     * dihitung di HP lalu dikirim lewat /sync. Validasi hanya bisa menolak
     * angka yang mustahil, bukan angka masuk akal yang dipalsukan. Karena
     * itu 'terverifikasi' bernilai false di sini dan true di papan harian --
     * aplikasi menampilkan bedanya supaya user tidak salah menyangka.
     */
    private function papanIq(Request $request, string $kolom, int $limit): JsonResponse
    {
        $user = $request->user();

        $top = UserIqScore::query()
            ->join('users', 'users.id', '=', 'user_iq_scores.user_id')
            ->whereNotNull("user_iq_scores.{$kolom}")
            ->where('users.sembunyi_dari_papan', false)
            ->orderByDesc("user_iq_scores.{$kolom}")
            // Penentu seri stabil, supaya urutan tidak berubah-ubah antar
            // permintaan ketika skornya sama persis.
            ->orderBy('user_iq_scores.user_id')
            ->limit($limit)
            ->get([
                'users.display_name',
                'users.name as nama_akun',
                "user_iq_scores.{$kolom} as iq",
                'user_iq_scores.user_id',
            ]);

        $milikSaya = UserIqScore::query()
            ->where('user_id', $user->id)
            ->value($kolom);

        return response()->json([
            'status' => 'ok',
            'papan' => $kolom,
            'terverifikasi' => false,
            'participants' => UserIqScore::query()
                ->whereNotNull($kolom)
                ->whereIn('user_id', User::idsTampil())
                ->count(),
            'display_name' => $user->display_name,
            'nama_tampil' => self::namaPapan($user->display_name, $user->name),
            'nama_otomatis' => self::pakaiNamaAkun($user->display_name),
            'sembunyi' => (bool) $user->sembunyi_dari_papan,
            'top' => $top->values()->map(function ($r, $i) use ($user) {
                $saya = (int) $r->user_id === (int) $user->id;

                return [
                    'rank' => $i + 1,
                    'display_name' => self::namaPapan($r->display_name, $r->nama_akun),
                    // Angka IQ hanya untuk pemiliknya. Lihat aturan 2 di atas.
                    'iq' => $saya ? (int) $r->iq : null,
                    'saya' => $saya,
                ];
            })->all(),
            'me' => $milikSaya === null ? null : [
                // Skor yang sama berbagi peringkat yang sama. Peserta yang
                // menyembunyikan diri tidak ikut dihitung, sama seperti di
                // daftar, supaya nomornya cocok.
                'rank' => UserIqScore::query()
                    ->where($kolom, '>', $milikSaya)
                    ->whereIn('user_id', User::idsTampil())
                    ->count() + 1,
                'iq' => (int) $milikSaya,
            ],
        ]);
    }

    // =====================================================================
    // GET /api/leaderboard/top-daily (TOP IQ DAILY - HALL OF FAME)
    // =====================================================================

    /**
     * Papan kehormatan: akumulasi jumlah terbanyak memenangkan tantangan harian.
     *
     * Berbeda dengan papan harian yang direset tiap hari, papan ini mencatat
     * siapa yang paling sering menjadi Juara 1 Tantangan Harian sepanjang masa.
     * Dinilai 100% oleh server sehingga 'terverifikasi' bernilai true.
     */
    public function topDaily(Request $request): JsonResponse
    {
        // Pastikan tanggal-tanggal lampau sudah dihitung poin peringkatnya (1-20)
        $this->settlePastPoints();

        $user = $request->user('sanctum') ?? $request->user();

        $top = DB::table('daily_points')
            ->join('users', 'users.id', '=', 'daily_points.user_id')
            ->where('users.sembunyi_dari_papan', false)
            ->select(
                'users.id as user_id',
                'users.display_name',
                'users.name as nama_akun',
                DB::raw('SUM(daily_points.points) as total_points'),
                DB::raw('COUNT(CASE WHEN daily_points.rank = 1 THEN 1 END) as total_wins'),
                DB::raw('MAX(daily_points.challenge_date) as last_win_date')
            )
            ->groupBy('users.id', 'users.display_name', 'users.name')
            ->orderByDesc('total_points')
            ->orderByDesc('total_wins')
            ->orderByDesc('last_win_date')
            ->limit(self::TOP_CHAMPIONS)
            ->get();

        $totalDays = DB::table('daily_points')->distinct('challenge_date')->count('challenge_date');
        $totalParticipants = DB::table('daily_points')
            ->whereIn('user_id', User::idsTampil())
            ->distinct('user_id')
            ->count('user_id');

        $myStats = $user ? DB::table('daily_points')
            ->where('user_id', $user->id)
            ->select(
                DB::raw('SUM(points) as total_points'),
                DB::raw('COUNT(CASE WHEN rank = 1 THEN 1 END) as total_wins')
            )
            ->first() : null;

        $myPoints = (int) ($myStats?->total_points ?? 0);
        $myWins = (int) ($myStats?->total_wins ?? 0);

        $myRank = null;
        if ($user && $myPoints > 0 && ! $user->sembunyi_dari_papan) {
            $higherCount = DB::table('daily_points')
                ->join('users', 'users.id', '=', 'daily_points.user_id')
                ->where('users.sembunyi_dari_papan', false)
                ->select('users.id')
                ->groupBy('users.id')
                ->havingRaw('SUM(daily_points.points) > ?', [$myPoints])
                ->get()
                ->count();

            $myRank = $higherCount + 1;
        }

        return response()->json([
            'status' => 'ok',
            'terverifikasi' => true,
            'papan' => 'top_daily',
            'total_days' => $totalDays,
            'participants' => $totalParticipants,
            'display_name' => $user?->display_name,
            'nama_tampil' => $user ? self::namaPapan($user->display_name, $user->name) : null,
            'nama_otomatis' => $user ? self::pakaiNamaAkun($user->display_name) : false,
            'sembunyi' => (bool) ($user?->sembunyi_dari_papan ?? false),
            'top' => $top->values()->map(function ($r, $i) use ($user) {
                $saya = $user ? ((int) $r->user_id === (int) $user->id) : false;

                return [
                    'rank' => $i + 1,
                    'display_name' => self::namaPapan($r->display_name, $r->nama_akun),
                    'total_points' => (int) $r->total_points,
                    'total_wins' => (int) $r->total_wins,
                    'last_win_date' => (string) $r->last_win_date,
                    'saya' => $saya,
                ];
            })->all(),
            'me' => [
                'rank' => $myRank,
                'total_points' => $myPoints,
                'total_wins' => $myWins,
            ],
        ]);
    }

    // =====================================================================
    // GET /api/leaderboard/games (TOP 50 ASAH OTAK)
    // =====================================================================

    /**
     * Papan peringkat Top 50 Player untuk permainan Asah Otak.
     *
     * Mendukung parameter opsional `?game=all|anagram|stroop|math_rush|memory_match|sudoku`.
     * Menyertakan posisi `me.rank` dari total `participants` bahkan jika
     * user berada di luar 50 besar, untuk memotivasi user mengejar Top 50.
     */
    public function games(Request $request): JsonResponse
    {
        $user = $request->user('sanctum') ?? $request->user();
        $gameParam = strtolower(trim((string) $request->query('game', 'all')));
        $game = in_array($gameParam, self::KUNCI_GAME_ASAH_OTAK, true) ? $gameParam : 'all';

        $visibleUsers = User::query()
            ->where('sembunyi_dari_papan', false)
            ->whereNotNull('game_high_scores')
            ->get(['id', 'name', 'display_name', 'game_high_scores']);

        $ranked = [];
        foreach ($visibleUsers as $u) {
            $scores = self::bersihkanSkorGame($u->game_high_scores);
            $gamesPlayed = 0;
            $totalScore = 0;
            foreach (self::KUNCI_GAME_ASAH_OTAK as $k) {
                $val = $scores[$k];
                if ($val > 0) {
                    $gamesPlayed++;
                    $totalScore += $val;
                }
            }

            $boardScore = $game === 'all' ? $totalScore : ($scores[$game] ?? 0);
            if ($boardScore <= 0) {
                continue;
            }

            $ranked[] = [
                'user_id' => (int) $u->id,
                'display_name' => self::namaPapan($u->display_name, $u->name),
                'score' => $boardScore,
                'total_score' => $totalScore,
                'games_played' => $gamesPlayed,
                'scores' => $scores,
            ];
        }

        usort($ranked, function (array $a, array $b) {
            if ($b['score'] !== $a['score']) {
                return $b['score'] <=> $a['score'];
            }
            if ($b['games_played'] !== $a['games_played']) {
                return $b['games_played'] <=> $a['games_played'];
            }

            return $a['user_id'] <=> $b['user_id'];
        });

        $totalParticipants = count($ranked);
        $topSlice = array_slice($ranked, 0, self::TOP_GAMES);
        $top50MinScore = ! empty($topSlice) ? (int) end($topSlice)['score'] : 0;

        $top = [];
        foreach ($topSlice as $idx => $row) {
            $saya = $user ? ($row['user_id'] === (int) $user->id) : false;
            $top[] = [
                'rank' => $idx + 1,
                'display_name' => $row['display_name'],
                'score' => (int) $row['score'],
                'games_played' => (int) $row['games_played'],
                'saya' => $saya,
            ];
        }

        $me = null;
        if ($user) {
            $myScores = self::bersihkanSkorGame($user->game_high_scores);
            $myGamesPlayed = 0;
            $myTotalScore = 0;
            foreach (self::KUNCI_GAME_ASAH_OTAK as $k) {
                if ($myScores[$k] > 0) {
                    $myGamesPlayed++;
                    $myTotalScore += $myScores[$k];
                }
            }
            $myBoardScore = $game === 'all' ? $myTotalScore : ($myScores[$game] ?? 0);

            $myRank = null;
            if ($myBoardScore > 0) {
                $higherCount = 0;
                foreach ($ranked as $r) {
                    if ($r['score'] > $myBoardScore) {
                        $higherCount++;
                    } else {
                        break;
                    }
                }
                $myRank = $higherCount + 1;
            }

            $me = [
                'rank' => $myRank,
                'score' => (int) $myBoardScore,
                'total_score' => (int) $myTotalScore,
                'games_played' => (int) $myGamesPlayed,
                'scores' => $myScores,
            ];
        }

        return response()->json([
            'status' => 'ok',
            'terverifikasi' => false,
            'papan' => 'games',
            'game' => $game,
            'participants' => $totalParticipants,
            'top_50_min_score' => $top50MinScore,
            'display_name' => $user?->display_name,
            'nama_tampil' => $user ? self::namaPapan($user->display_name, $user->name) : null,
            'nama_otomatis' => $user ? self::pakaiNamaAkun($user->display_name) : false,
            'sembunyi' => (bool) ($user?->sembunyi_dari_papan ?? false),
            'top' => $top,
            'me' => $me,
        ]);
    }

    /**
     * Normalisasi peta skor game Asah Otak milik user.
     *
     * @return array<string, int>
     */
    private static function bersihkanSkorGame(mixed $rawScores): array
    {
        $input = is_array($rawScores) ? $rawScores : [];
        $hasil = [];
        foreach (self::KUNCI_GAME_ASAH_OTAK as $kunci) {
            $val = isset($input[$kunci]) && is_numeric($input[$kunci])
                ? max(0, min((int) $input[$kunci], self::REKOR_GAME_MAKS))
                : 0;
            $hasil[$kunci] = $val;
        }

        return $hasil;
    }

    /**
     * Hitung dan kunci poin peringkat Tantangan Harian (1-20) untuk semua tanggal lampau.
     *
     * Juara 1 = 7 poin, Juara 2 = 5 poin, Juara 3 = 3 poin,
     * Juara 4 = 2 poin, Peringkat 5 s/d 20 = 1 poin.
     */
    private function settlePastPoints(): void
    {
        $today = $this->today();

        $unsettledDates = DailyAttempt::query()
            ->where('challenge_date', '<', $today)
            ->whereNotNull('submitted_at')
            ->whereNotIn('challenge_date', function ($q) {
                $q->select('challenge_date')->from('daily_points');
            })
            ->distinct()
            ->pluck('challenge_date');

        foreach ($unsettledDates as $date) {
            $dateStr = $date instanceof Carbon ? $date->toDateString() : (string) $date;

            $attempts = DailyAttempt::query()
                ->where('challenge_date', $dateStr)
                ->whereNotNull('submitted_at')
                ->whereIn('user_id', User::idsTampil())
                ->orderByDesc('correct')
                ->orderBy('duration_ms')
                ->orderBy('submitted_at')
                ->limit(20)
                ->get();

            $rows = [];
            $now = now();
            foreach ($attempts as $idx => $att) {
                $rank = $idx + 1;
                $points = match ($rank) {
                    1 => 7,
                    2 => 5,
                    3 => 3,
                    4 => 2,
                    default => ($rank >= 5 && $rank <= 20) ? 1 : 0,
                };

                if ($points > 0) {
                    $rows[] = [
                        'challenge_date' => $dateStr,
                        'user_id' => $att->user_id,
                        'rank' => $rank,
                        'points' => $points,
                        'correct' => $att->correct,
                        'total' => $att->total ?? 30,
                        'duration_ms' => $att->duration_ms,
                        'created_at' => $now,
                        'updated_at' => $now,
                    ];
                }
            }

            if (! empty($rows)) {
                DB::table('daily_points')->insertOrIgnore($rows);
            }
        }
    }
}
