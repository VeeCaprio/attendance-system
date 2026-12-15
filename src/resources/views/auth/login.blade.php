<!DOCTYPE html>
<html lang="id" class="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>Login - AttendanceSys</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="{{ asset('css/liquid-glass.css') }}?v={{ filemtime(public_path('css/liquid-glass.css')) }}">
</head>
<body class="lg-body min-h-screen">
    <div class="lg-aurora" aria-hidden="true">
        <span></span>
        <span></span>
        <span></span>
    </div>

    <main class="lg-auth-shell">
        <div class="lg-auth-grid">
            <section class="lg-card lg-auth-brand lg-fade-up">
                <div>
                    <div class="mb-8 flex items-center gap-3">
                        <span class="lg-brand-icon">
                            <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </span>
                        <div>
                            <p class="lg-brand-title">AttendanceSys</p>
                            <p class="lg-brand-subtitle">Smart Attendance</p>
                        </div>
                    </div>

                    <span class="lg-pill">
                        <span class="lg-pill-dot"></span>
                        Sistem absensi terintegrasi
                    </span>

                    <h1 class="mt-6 text-4xl font-extrabold leading-[1.05] tracking-[-0.045em] text-white">
                        Absensi modern,
                        <span class="lg-gradient-text">tanpa ribet.</span>
                    </h1>

                    <p class="mt-5 max-w-md text-sm leading-relaxed text-slate-400">
                        Kelola kehadiran, cuti, dan izin dalam satu ruang kerja yang ringan.
                        Foto check-in langsung dari kamera, lokasi terekam otomatis.
                    </p>

                    <div class="mt-8 space-y-1">
                        <div class="lg-auth-feature">
                            <span class="lg-auth-feature-icon">
                                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </span>
                            <div>
                                <p class="text-sm font-semibold text-white">Tiga shift profesional</p>
                                <p class="text-xs text-slate-400">Pagi, siang, dan malam dengan toleransi telat.</p>
                            </div>
                        </div>

                        <div class="lg-auth-feature">
                            <span class="lg-auth-feature-icon">
                                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/>
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"/>
                                </svg>
                            </span>
                            <div>
                                <p class="text-sm font-semibold text-white">Validasi lokasi</p>
                                <p class="text-xs text-slate-400">Geofence kantor dan penolakan mock GPS.</p>
                            </div>
                        </div>

                        <div class="lg-auth-feature">
                            <span class="lg-auth-feature-icon">
                                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/>
                                </svg>
                            </span>
                            <div>
                                <p class="text-sm font-semibold text-white">Bukti kehadiran aman</p>
                                <p class="text-xs text-slate-400">Foto check-in dan check-out tersimpan terpisah.</p>
                            </div>
                        </div>
                    </div>
                </div>

                <p class="mt-10 text-xs text-slate-500">
                    &copy; {{ date('Y') }} AttendanceSys. Dibuat untuk tim yang bergerak cepat.
                </p>
            </section>

            <section class="lg-card lg-auth-card lg-fade-up lg-delay-1">
                <div class="mb-7">
                    <p class="lg-eyebrow">Welcome back</p>
                    <h2 class="mt-1 text-2xl font-bold tracking-[-0.03em] text-white">Masuk ke akun kamu</h2>
                    <p class="mt-2 text-sm text-slate-400">Gunakan email dan password yang diberikan admin.</p>
                </div>

                @if (session('status'))
                    <div class="lg-flash lg-flash-success mb-5">{{ session('status') }}</div>
                @endif

                <form method="POST" action="{{ route('login') }}" class="lg-form-grid">
                    @csrf

                    <div>
                        <label for="email" class="lg-label">Email</label>
                        <input
                            id="email"
                            type="email"
                            name="email"
                            value="{{ old('email') }}"
                            placeholder="nama@perusahaan.com"
                            autocomplete="username"
                            required
                            autofocus
                            class="lg-input @error('email') border-rose-400/60 @enderror">
                        @error('email')
                            <p class="mt-2 text-xs text-rose-300">{{ $message }}</p>
                        @enderror
                    </div>

                    <div>
                        <div class="flex items-center justify-between">
                            <label for="password" class="lg-label">Password</label>
                            @if (Route::has('password.request'))
                                <a href="{{ route('password.request') }}" class="mb-1.5 text-xs font-semibold text-violet-300 hover:text-white">
                                    Lupa password?
                                </a>
                            @endif
                        </div>
                        <input
                            id="password"
                            type="password"
                            name="password"
                            placeholder="Masukkan password"
                            autocomplete="current-password"
                            required
                            class="lg-input @error('password') border-rose-400/60 @enderror">
                        @error('password')
                            <p class="mt-2 text-xs text-rose-300">{{ $message }}</p>
                        @enderror
                    </div>

                    <label class="flex items-center gap-2.5 text-sm text-slate-300">
                        <input type="checkbox" name="remember" class="lg-checkbox">
                        Ingat perangkat ini
                    </label>

                    <button type="submit" class="lg-btn lg-btn-primary w-full">
                        <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14m-5 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h7a3 3 0 013 3v1"/>
                        </svg>
                        Masuk
                    </button>
                </form>

                <div class="my-6 flex items-center gap-3">
                    <div class="h-px flex-1 bg-white/10"></div>
                    <span class="text-[0.68rem] font-semibold uppercase tracking-[0.16em] text-slate-500">Demo</span>
                    <div class="h-px flex-1 bg-white/10"></div>
                </div>

                <div class="space-y-2.5 rounded-2xl border border-white/10 bg-slate-950/30 p-3.5">
                    <div class="flex flex-wrap items-center justify-between gap-2">
                        <span class="text-xs text-slate-400">Karyawan</span>
                        <span class="lg-code">karyawan@company.com / karyawan123</span>
                    </div>
                    <div class="flex flex-wrap items-center justify-between gap-2">
                        <span class="text-xs text-slate-400">Admin</span>
                        <span class="lg-code">admin@admin.com / 12345678</span>
                    </div>
                    <a href="{{ url('/admin/login') }}" class="mt-1 inline-flex items-center gap-1.5 text-xs font-semibold text-cyan-300 hover:text-white">
                        Buka panel admin
                        <svg class="h-3.5 w-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 8l4 4m0 0l-4 4m4-4H3"/>
                        </svg>
                    </a>
                </div>

                <p class="mt-6 text-center text-sm text-slate-400">
                    Belum punya akun?
                    <a href="{{ route('register') }}" class="lg-link">Daftar sekarang</a>
                </p>
            </section>
        </div>
    </main>
</body>
</html>
