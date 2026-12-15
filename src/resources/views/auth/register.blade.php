<!DOCTYPE html>
<html lang="id" class="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <title>Daftar - AttendanceSys</title>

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
                        Mulai dalam satu menit
                    </span>

                    <h1 class="mt-6 text-4xl font-extrabold leading-[1.05] tracking-[-0.045em] text-white">
                        Satu akun untuk
                        <span class="lg-gradient-text">semua kebutuhan.</span>
                    </h1>

                    <p class="mt-5 max-w-md text-sm leading-relaxed text-slate-400">
                        Daftar untuk mengakses dashboard absensi, pengajuan cuti, izin, dan riwayat
                        kehadiran dalam satu tempat.
                    </p>

                    <div class="mt-8 space-y-1">
                        <div class="lg-auth-feature">
                            <span class="lg-auth-feature-icon">
                                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z"/>
                                </svg>
                            </span>
                            <div>
                                <p class="text-sm font-semibold text-white">Cepat dan ringan</p>
                                <p class="text-xs text-slate-400">Antarmuka bersih, fokus pada pekerjaan.</p>
                            </div>
                        </div>

                        <div class="lg-auth-feature">
                            <span class="lg-auth-feature-icon">
                                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/>
                                </svg>
                            </span>
                            <div>
                                <p class="text-sm font-semibold text-white">Data terlindungi</p>
                                <p class="text-xs text-slate-400">Password terenkripsi dan sesi aman.</p>
                            </div>
                        </div>
                    </div>
                </div>

                <p class="mt-10 text-xs text-slate-500">
                    &copy; {{ date('Y') }} AttendanceSys. Semua hak dilindungi.
                </p>
            </section>

            <section class="lg-card lg-auth-card lg-fade-up lg-delay-1">
                <div class="mb-7">
                    <p class="lg-eyebrow">Create account</p>
                    <h2 class="mt-1 text-2xl font-bold tracking-[-0.03em] text-white">Daftar akun baru</h2>
                    <p class="mt-2 text-sm text-slate-400">Isi data di bawah untuk membuat akun.</p>
                </div>

                <form method="POST" action="{{ route('register') }}" class="lg-form-grid">
                    @csrf

                    <div>
                        <label for="name" class="lg-label">Nama lengkap</label>
                        <input
                            id="name"
                            type="text"
                            name="name"
                            value="{{ old('name') }}"
                            placeholder="Nama lengkap"
                            autocomplete="name"
                            required
                            autofocus
                            class="lg-input @error('name') border-rose-400/60 @enderror">
                        @error('name')
                            <p class="mt-2 text-xs text-rose-300">{{ $message }}</p>
                        @enderror
                    </div>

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
                            class="lg-input @error('email') border-rose-400/60 @enderror">
                        @error('email')
                            <p class="mt-2 text-xs text-rose-300">{{ $message }}</p>
                        @enderror
                    </div>

                    <div>
                        <label for="password" class="lg-label">Password</label>
                        <input
                            id="password"
                            type="password"
                            name="password"
                            placeholder="Minimal 8 karakter"
                            autocomplete="new-password"
                            required
                            class="lg-input @error('password') border-rose-400/60 @enderror">
                        <div class="progress-bar mt-3">
                            <div id="passwordStrength" class="progress-fill" style="width: 0%"></div>
                        </div>
                        @error('password')
                            <p class="mt-2 text-xs text-rose-300">{{ $message }}</p>
                        @enderror
                    </div>

                    <div>
                        <label for="password_confirmation" class="lg-label">Konfirmasi password</label>
                        <input
                            id="password_confirmation"
                            type="password"
                            name="password_confirmation"
                            placeholder="Ulangi password"
                            autocomplete="new-password"
                            required
                            class="lg-input">
                    </div>

                    <button type="submit" class="lg-btn lg-btn-primary w-full">
                        <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18 9v3m0 0v3m0-3h3m-3 0h-3m-2-5a4 4 0 11-8 0 4 4 0 018 0zM3 20a6 6 0 0112 0v1H3v-1z"/>
                        </svg>
                        Buat akun
                    </button>
                </form>

                <p class="mt-6 text-center text-sm text-slate-400">
                    Sudah punya akun?
                    <a href="{{ route('login') }}" class="lg-link">Masuk di sini</a>
                </p>

                <p class="mt-5 flex items-center justify-center gap-2 text-xs text-slate-500">
                    <svg class="h-3.5 w-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"/>
                    </svg>
                    Data Anda aman dan terlindungi
                </p>
            </section>
        </div>
    </main>

    <script>
        const passwordInput = document.getElementById('password');
        const confirmInput = document.getElementById('password_confirmation');
        const strengthBar = document.getElementById('passwordStrength');

        function checkPasswordStrength(password) {
            let strength = 0;

            if (password.length >= 6) strength += 25;
            if (password.match(/[a-z]+/)) strength += 25;
            if (password.match(/[A-Z]+/)) strength += 25;
            if (password.match(/[0-9]+/)) strength += 25;
            if (password.match(/[$@#&!]+/)) strength += 25;

            if (strength <= 25) {
                strengthBar.style.background = 'linear-gradient(90deg, #fb7185, #f43f5e)';
                strengthBar.style.width = '25%';
            } else if (strength <= 50) {
                strengthBar.style.background = 'linear-gradient(90deg, #fbbf24, #f59e0b)';
                strengthBar.style.width = '50%';
            } else if (strength <= 75) {
                strengthBar.style.background = 'linear-gradient(90deg, #60a5fa, #3b82f6)';
                strengthBar.style.width = '75%';
            } else {
                strengthBar.style.background = 'linear-gradient(90deg, #34d399, #06b6d4)';
                strengthBar.style.width = '100%';
            }

            return strength;
        }

        passwordInput.addEventListener('input', function () {
            checkPasswordStrength(this.value);
        });

        confirmInput.addEventListener('input', function () {
            if (this.value !== passwordInput.value) {
                this.style.borderColor = 'rgba(251, 113, 133, .7)';
            } else {
                this.style.borderColor = 'rgba(52, 211, 153, .7)';
            }
        });
    </script>
</body>
</html>
