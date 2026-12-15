<!DOCTYPE html>
<html lang="id" class="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AttendanceSys</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="{{ asset('css/liquid-glass.css') }}?v={{ filemtime(public_path('css/liquid-glass.css')) }}">
</head>

<body class="lg-body min-h-screen text-white">
<div class="lg-aurora" aria-hidden="true">
    <span></span>
    <span></span>
    <span></span>
</div>

<div class="lg-shell">

    {{-- SIDEBAR --}}
    <aside class="lg-sidebar">
        <div class="lg-sidebar-brand">
            <a href="{{ route('absen') }}" class="lg-brand-icon" aria-label="AttendanceSys">
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                </svg>
            </a>
            <div>
                <p class="lg-brand-title">AttendanceSys</p>
                <p class="lg-brand-subtitle">Employee Portal</p>
            </div>
        </div>

        <div class="lg-profile-card">
            <div class="lg-avatar">{{ strtoupper(substr(auth()->user()->name, 0, 1)) }}</div>
            <div class="min-w-0">
                <p class="truncate text-sm font-semibold text-white">{{ auth()->user()->name }}</p>
                <p class="text-[0.68rem] uppercase tracking-[0.14em] text-slate-400">Employee</p>
            </div>
        </div>

        <nav class="lg-nav flex-1">
            <a href="{{ route('absen') }}" class="lg-nav-link active">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6"/>
                </svg>
                Dashboard
            </a>

            <a href="{{ route('attendance.history') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                </svg>
                Riwayat Absensi
            </a>

            <a href="{{ route('user.leave.create') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                </svg>
                Pengajuan Cuti
            </a>

            <a href="{{ route('user.permission.create') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"/>
                </svg>
                Izin &amp; Sakit
            </a>

            <a href="{{ route('profile.edit') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                </svg>
                Profil
            </a>

            @if(auth()->user()->hasRole('super_admin'))
                <a href="{{ route('employees.index') }}" class="lg-nav-link">
                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"/>
                    </svg>
                    Employees
                </a>
            @endif
        </nav>

        <form action="{{ route('logout') }}" method="POST" class="mt-4">
            @csrf
            <button type="submit" class="lg-nav-link lg-nav-link-danger w-full">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"/>
                </svg>
                Logout
            </button>
        </form>
    </aside>

    {{-- MAIN CONTENT --}}
    <main class="lg-main lg-content">
        <div class="lg-page">
            {{-- HEADER --}}
            <div class="mb-8 flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
                <div>
                    <div class="mb-2 flex items-center gap-2">
                        <span class="lg-pill">
                            <span class="lg-pill-dot"></span>
                            Live dashboard
                        </span>
                    </div>
                    <h1 class="lg-page-title">Attendance Dashboard</h1>
                    <p class="lg-page-subtitle">
                        {{ now()->format('l, d F Y') }} · {{ now()->format('H:i') }} WIB
                    </p>
                </div>

                <div class="lg-pill w-fit">
                    <svg class="h-3.5 w-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                    </svg>
                    Week {{ now()->weekOfYear }}
                </div>
            </div>

            {{-- FLASH --}}
            @if(session('success'))
                <div class="lg-flash lg-flash-success mb-5 flex items-center gap-3">
                    <svg class="h-4 w-4 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                    </svg>
                    {{ session('success') }}
                </div>
            @endif

            @if(session('error'))
                <div class="lg-flash lg-flash-danger mb-5 flex items-center gap-3">
                    <svg class="h-4 w-4 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                    </svg>
                    {{ session('error') }}
                </div>
            @endif

            {{-- STATUS + QUICK ACTIONS --}}
            <div class="mb-6 grid grid-cols-1 gap-5 xl:grid-cols-[1.4fr_1fr]">
                <section class="lg-card p-6 sm:p-7">
                    <div class="mb-5 flex items-center justify-between gap-3">
                        <div>
                            <p class="lg-eyebrow mb-1">Today's attendance</p>
                            <h2 class="text-lg font-bold text-white">Status Kehadiran Hari Ini</h2>
                        </div>
                        <span class="lg-pill">{{ now()->format('H:i') }} WIB</span>
                    </div>

                    @if ($todayAttendance)
                        <div class="mb-6 grid grid-cols-3 gap-3">
                            <div class="rounded-2xl border border-white/10 bg-slate-950/30 p-4">
                                <p class="text-[0.68rem] uppercase tracking-[0.12em] text-slate-400">Check In</p>
                                <p class="mt-1 text-2xl font-bold text-emerald-300">
                                    {{ $todayAttendance->check_in?->format('H:i') ?? '-' }}
                                </p>
                            </div>

                            <div class="rounded-2xl border border-white/10 bg-slate-950/30 p-4">
                                <p class="text-[0.68rem] uppercase tracking-[0.12em] text-slate-400">Check Out</p>
                                <p class="mt-1 text-2xl font-bold text-sky-300">
                                    {{ $todayAttendance->check_out?->format('H:i') ?? '-' }}
                                </p>
                            </div>

                            <div class="rounded-2xl border border-white/10 bg-slate-950/30 p-4">
                                <p class="text-[0.68rem] uppercase tracking-[0.12em] text-slate-400">Status</p>
                                <p class="mt-1 text-lg font-bold {{ $todayAttendance->is_late ? 'text-amber-300' : 'text-emerald-300' }}">
                                    {{ $todayAttendance->is_late ? 'Terlambat' : 'Hadir' }}
                                </p>
                            </div>
                        </div>

                        @if (! $todayAttendance->check_out)
                            <form method="POST" action="{{ route('check.out') }}">
                                @csrf
                                <input type="hidden" name="shift_id" value="{{ $todayAttendance->shift_id }}">

                                <button class="lg-btn lg-btn-danger w-full">
                                    CHECK OUT
                                </button>
                            </form>
                        @else
                            <div class="flex items-center justify-center gap-2 rounded-2xl border border-emerald-400/25 bg-emerald-500/10 px-5 py-3.5 text-center font-semibold text-emerald-200">
                                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                                Absensi hari ini selesai
                            </div>
                        @endif
                    @else
                        @php
                            $activeShift = $shifts->firstWhere('can_attend', true);
                        @endphp

                        <div class="mb-5 flex items-center gap-3 rounded-2xl border border-white/10 bg-slate-950/30 p-4">
                            <span class="flex h-10 w-10 flex-none items-center justify-center rounded-xl bg-violet-500/15 text-violet-200">
                                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                            </span>
                            <div>
                                <p class="text-sm font-semibold text-white">Kamu belum check in hari ini</p>
                                <p class="text-xs text-slate-400">
                                    @if ($activeShift)
                                        Shift {{ $activeShift->name }} sedang aktif. Ambil selfie untuk check in.
                                    @else
                                        Tidak ada shift yang sedang aktif saat ini.
                                    @endif
                                </p>
                            </div>
                        </div>

                        @if ($activeShift)
                            <form method="POST" action="{{ route('check.in') }}" enctype="multipart/form-data" class="space-y-4">
                                @csrf
                                <input type="hidden" name="shift_id" value="{{ $activeShift->id }}">

                                <div>
                                    <label for="today_photo" class="lg-label">Foto selfie</label>
                                    <input
                                        id="today_photo"
                                        type="file"
                                        name="photo"
                                        accept="image/*"
                                        capture="user"
                                        required
                                        class="lg-input p-2 text-sm">
                                </div>

                                <button class="lg-btn lg-btn-primary w-full">
                                    CHECK IN
                                </button>
                            </form>
                        @else
                            <div class="rounded-2xl border border-white/10 bg-white/5 px-5 py-3.5 text-center text-sm text-slate-400">
                                Check in akan tersedia saat shift dimulai.
                            </div>
                        @endif
                    @endif

                    <div class="mt-6 grid grid-cols-2 gap-2.5 sm:grid-cols-4">
                        <a href="{{ route('absen') }}" class="rounded-2xl border border-white/10 bg-white/5 p-3 text-center transition hover:border-violet-300/40 hover:bg-white/10">
                            <svg class="mx-auto h-5 w-5 text-violet-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z"/>
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z"/>
                            </svg>
                            <div class="mt-1.5 text-xs font-semibold text-white">Absensi</div>
                        </a>

                        <a href="{{ route('user.leave.create') }}" class="rounded-2xl border border-white/10 bg-white/5 p-3 text-center transition hover:border-violet-300/40 hover:bg-white/10">
                            <svg class="mx-auto h-5 w-5 text-sky-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 13.255A23.931 23.931 0 0112 15c-3.183 0-6.22-.62-9-1.745M16 6V4a2 2 0 00-2-2h-4a2 2 0 00-2 2v2m4 6h.01M5 20h14a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z"/>
                            </svg>
                            <div class="mt-1.5 text-xs font-semibold text-white">Cuti</div>
                        </a>

                        <a href="{{ route('user.permission.create') }}" class="rounded-2xl border border-white/10 bg-white/5 p-3 text-center transition hover:border-violet-300/40 hover:bg-white/10">
                            <svg class="mx-auto h-5 w-5 text-rose-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"/>
                            </svg>
                            <div class="mt-1.5 text-xs font-semibold text-white">Izin</div>
                        </a>

                        <a href="{{ route('attendance.history') }}" class="rounded-2xl border border-white/10 bg-white/5 p-3 text-center transition hover:border-violet-300/40 hover:bg-white/10">
                            <svg class="mx-auto h-5 w-5 text-amber-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                            <div class="mt-1.5 text-xs font-semibold text-white">Riwayat</div>
                        </a>
                    </div>
                </section>

                <section class="lg-card p-6 sm:p-7">
                    <p class="lg-eyebrow mb-1">Monthly pulse</p>
                    <h2 class="text-lg font-bold text-white">Ringkasan Bulan Ini</h2>

                    <div class="mt-6 flex items-end justify-between gap-4">
                        <div>
                            <p class="lg-stat-value">{{ $monthlyAttendance }}</p>
                            <p class="mt-2 text-sm text-slate-400">Kehadiran tercatat</p>
                        </div>
                        <span class="lg-badge lg-badge-violet">{{ $attendancePercentage }}%</span>
                    </div>

                    <div class="progress-bar mt-4">
                        <div class="progress-fill" style="width: {{ min(100, $attendancePercentage) }}%"></div>
                    </div>

                    <div class="mt-5 grid grid-cols-3 gap-2">
                        <div class="rounded-xl border border-white/10 bg-white/5 p-3 text-center">
                            <p class="text-lg font-bold text-emerald-300">{{ $monthlyAttendance }}</p>
                            <p class="text-[0.66rem] uppercase tracking-[0.08em] text-slate-400">Hadir</p>
                        </div>
                        <div class="rounded-xl border border-white/10 bg-white/5 p-3 text-center">
                            <p class="text-lg font-bold text-amber-300">{{ $lateCount }}</p>
                            <p class="text-[0.66rem] uppercase tracking-[0.08em] text-slate-400">Telat</p>
                        </div>
                        <div class="rounded-xl border border-white/10 bg-white/5 p-3 text-center">
                            <p class="text-lg font-bold text-sky-300">{{ $leaveCount + $sickCount }}</p>
                            <p class="text-[0.66rem] uppercase tracking-[0.08em] text-slate-400">Cuti / Izin</p>
                        </div>
                    </div>
                </section>
            </div>

            {{-- MONTHLY STATS --}}
            <div class="mb-8 grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
                <div class="lg-card lg-card-hover p-5">
                    <p class="text-sm text-slate-400">Kehadiran Bulan Ini</p>
                    <h2 class="mt-1 text-3xl font-bold text-emerald-300">{{ $monthlyAttendance }}</h2>
                    <p class="mt-1 text-sm text-slate-500">Hari hadir</p>
                </div>

                <div class="lg-card lg-card-hover p-5">
                    <p class="text-sm text-slate-400">Terlambat</p>
                    <h2 class="mt-1 text-3xl font-bold text-amber-300">{{ $lateCount }}</h2>
                    <p class="mt-1 text-sm text-slate-500">Kali</p>
                </div>

                <div class="lg-card lg-card-hover p-5">
                    <p class="text-sm text-slate-400">Cuti</p>
                    <h2 class="mt-1 text-3xl font-bold text-violet-300">{{ $leaveCount }}</h2>
                    <p class="mt-1 text-sm text-slate-500">Hari</p>
                </div>

                <div class="lg-card lg-card-hover p-5">
                    <p class="text-sm text-slate-400">Sakit</p>
                    <h2 class="mt-1 text-3xl font-bold text-rose-300">{{ $sickCount }}</h2>
                    <p class="mt-1 text-sm text-slate-500">Hari</p>
                </div>
            </div>

            {{-- TODAY'S SHIFTS --}}
            <div class="mb-3 flex items-center justify-between">
                <h2 class="text-sm font-semibold uppercase tracking-wider text-slate-300">Today's Shifts</h2>
                <span class="lg-pill">{{ now()->format('l') }}</span>
            </div>

            <div class="space-y-3">
                @forelse($shifts as $shift)
                    @php $attendance = $attendances[$shift->id] ?? null; @endphp

                    <div class="glass lg-card-hover rounded-2xl p-5
                        @if($shift->time_status == 'active') shift-active
                        @elseif($shift->time_status == 'upcoming') shift-upcoming
                        @else shift-expired @endif">

                        <div class="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                            {{-- LEFT: Shift Info --}}
                            <div class="flex items-center gap-4">
                                <div class="flex h-11 w-11 flex-shrink-0 items-center justify-center rounded-xl
                                    @if($shift->time_status == 'active') bg-emerald-500/20
                                    @elseif($shift->time_status == 'upcoming') bg-sky-500/20
                                    @else bg-slate-500/20 @endif">
                                    <svg class="h-5 w-5
                                        @if($shift->time_status == 'active') text-emerald-300
                                        @elseif($shift->time_status == 'upcoming') text-sky-300
                                        @else text-slate-400 @endif"
                                        fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                    </svg>
                                </div>

                                <div>
                                    <div class="mb-1 flex items-center gap-2">
                                        <h3 class="text-sm font-semibold text-white">{{ $shift->name }}</h3>

                                        @if($shift->time_status == 'active')
                                            <span class="lg-badge lg-badge-success">● Active</span>
                                        @elseif($shift->time_status == 'upcoming')
                                            <span class="lg-badge lg-badge-info">● Upcoming</span>
                                        @else
                                            <span class="lg-badge">● Expired</span>
                                        @endif
                                    </div>
                                    <p class="flex items-center gap-1.5 text-sm text-slate-400">
                                        <svg class="h-3.5 w-3.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                        </svg>
                                        {{ \Carbon\Carbon::parse($shift->start_time)->format('H:i') }} — {{ \Carbon\Carbon::parse($shift->end_time)->format('H:i') }}
                                    </p>
                                </div>
                            </div>

                            {{-- RIGHT: Action + Info --}}
                            <div class="flex items-center gap-4">
                                @if($attendance)
                                    <div class="text-right text-xs text-slate-400">
                                        <div class="flex items-center justify-end gap-1">
                                            <svg class="h-3 w-3 text-emerald-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14"/>
                                            </svg>
                                            <span>Masuk {{ \Carbon\Carbon::parse($attendance->check_in)->format('H:i') }}</span>
                                        </div>
                                        @if($attendance->check_out)
                                            <div class="mt-0.5 flex items-center justify-end gap-1">
                                                <svg class="h-3 w-3 text-rose-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7l5 5m0 0l-5 5m5-5H6"/>
                                                </svg>
                                                <span>Keluar {{ \Carbon\Carbon::parse($attendance->check_out)->format('H:i') }}</span>
                                            </div>
                                            @if($attendance->work_duration)
                                                <div class="mt-0.5 text-slate-500">
                                                    ⏱ {{ floor($attendance->work_duration / 60) }}j {{ $attendance->work_duration % 60 }}m
                                                </div>
                                            @endif
                                        @endif
                                        <div class="mt-1">
                                            <span class="lg-badge {{ $attendance->status == 'terlambat' ? 'lg-badge-danger' : 'lg-badge-success' }}">
                                                {{ ucfirst($attendance->status ?? 'hadir') }}
                                                @if($attendance->is_late && $attendance->late_duration > 0)
                                                    (+{{ $attendance->late_duration }}m)
                                                @endif
                                            </span>
                                        </div>
                                    </div>
                                @endif

                                @if(!$attendance)
                                    @if($shift->can_attend)
                                        <form method="POST" action="{{ route('check.in') }}" enctype="multipart/form-data" class="flex flex-col gap-2">
                                            @csrf
                                            <input type="hidden" name="shift_id" value="{{ $shift->id }}">
                                            <input
                                                type="file"
                                                name="photo"
                                                accept="image/*"
                                                capture="user"
                                                required
                                                class="lg-input p-2 text-sm">
                                            <button class="lg-btn lg-btn-primary">
                                                Check In
                                            </button>
                                        </form>
                                    @else
                                        <button disabled class="cursor-not-allowed rounded-xl border border-white/10 bg-white/5 px-5 py-2.5 text-sm font-medium text-slate-500">
                                            Not Available
                                        </button>
                                    @endif
                                @elseif($attendance && !$attendance->check_out)
                                    <form method="POST" action="{{ route('check.out') }}" enctype="multipart/form-data" class="flex flex-col gap-2">
                                        @csrf
                                        <input type="hidden" name="shift_id" value="{{ $shift->id }}">
                                        <input
                                            type="file"
                                            name="photo"
                                            accept="image/*"
                                            capture="user"
                                            class="lg-input p-2 text-sm">
                                        <button class="lg-btn lg-btn-danger">
                                            Check Out
                                        </button>
                                    </form>
                                @else
                                    <div class="flex items-center gap-2 text-sm font-medium text-emerald-300">
                                        <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                        </svg>
                                        Selesai
                                    </div>
                                @endif
                            </div>
                        </div>
                    </div>
                @empty
                    <div class="lg-card p-12 text-center">
                        <div class="mx-auto mb-4 flex h-16 w-16 items-center justify-center rounded-2xl bg-violet-500/10">
                            <svg class="h-8 w-8 text-violet-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                            </svg>
                        </div>
                        <p class="font-medium text-slate-300">Tidak ada shift hari ini</p>
                        <p class="mt-1 text-sm text-slate-500">Nikmati hari liburmu.</p>
                    </div>
                @endforelse
            </div>

            {{-- THREE COLUMNS --}}
            <div class="mt-8 grid grid-cols-1 gap-6 xl:grid-cols-3">
                {{-- RIWAYAT 7 HARI --}}
                <div class="lg-card p-6">
                    <div class="mb-4 flex items-center justify-between">
                        <h2 class="text-lg font-bold text-white">Riwayat 7 Hari Terakhir</h2>
                        <a href="{{ route('attendance.history') }}" class="text-sm font-semibold text-violet-300 hover:text-white">
                            Lihat Semua
                        </a>
                    </div>

                    <div class="space-y-3">
                        @forelse ($lastAttendances as $attendance)
                            <div class="flex items-center justify-between border-b border-white/10 pb-3 last:border-0 last:pb-0">
                                <div>
                                    <p class="font-semibold text-white">
                                        {{ $attendance->check_in?->format('d M Y') ?? $attendance->created_at?->format('d M Y') }}
                                    </p>
                                    <p class="text-sm text-slate-400">
                                        {{ $attendance->check_in?->format('H:i') ?? '-' }}
                                        -
                                        {{ $attendance->check_out?->format('H:i') ?? '-' }}
                                    </p>
                                </div>

                                <span class="lg-badge lg-badge-success">
                                    {{ ucfirst($attendance->status ?? 'hadir') }}
                                </span>
                            </div>
                        @empty
                            <p class="text-sm text-slate-400">Belum ada riwayat absensi.</p>
                        @endforelse
                    </div>
                </div>

                {{-- KALENDER --}}
                <div class="lg-card p-6">
                    <h2 class="mb-4 text-lg font-bold text-white">Kalender Kehadiran</h2>

                    <div class="grid grid-cols-7 gap-1.5 text-center text-sm">
                        @for ($day = 1; $day <= $daysInMonth; $day++)
                            @php
                                $items = $calendarAttendances->get($day);
                                $isToday = $day === $today;
                                $hasAttendance = $items && $items->count() > 0;
                                $isLate = $items?->where('is_late', true)->count() > 0;
                            @endphp

                            <div class="rounded-lg p-2
                                @if($isToday) bg-violet-600 text-white
                                @elseif($isLate) bg-amber-500/20 text-amber-200
                                @elseif($hasAttendance) bg-emerald-500/20 text-emerald-200
                                @else bg-white/5 text-slate-500
                                @endif">
                                {{ $day }}
                            </div>
                        @endfor
                    </div>

                    <div class="mt-4 flex flex-wrap gap-3 text-xs text-slate-400">
                        <span class="inline-flex items-center gap-1.5"><span class="h-2 w-2 rounded-full bg-emerald-400"></span>Hadir</span>
                        <span class="inline-flex items-center gap-1.5"><span class="h-2 w-2 rounded-full bg-amber-400"></span>Terlambat</span>
                        <span class="inline-flex items-center gap-1.5"><span class="h-2 w-2 rounded-full bg-violet-400"></span>Hari ini</span>
                    </div>
                </div>

                {{-- PENGUMUMAN --}}
                <div class="lg-card p-6">
                    <h2 class="mb-4 text-lg font-bold text-white">Pengumuman Terbaru</h2>

                    <div class="space-y-4">
                        @forelse ($announcements as $announcement)
                            <div class="border-b border-white/10 pb-4 last:border-0 last:pb-0">
                                <h3 class="font-semibold text-white">{{ $announcement->title }}</h3>
                                <p class="mt-1 text-sm text-slate-400">{{ $announcement->content }}</p>
                            </div>
                        @empty
                            <p class="text-sm text-slate-400">Belum ada pengumuman.</p>
                        @endforelse
                    </div>
                </div>
            </div>

            {{-- PENGAJUAN TERBARU --}}
            <div class="lg-card mt-6 p-6">
                <div class="mb-5 flex items-center justify-between">
                    <h2 class="text-lg font-bold text-white">Pengajuan Terbaru</h2>
                    <div class="flex gap-2">
                        <a href="{{ route('user.leave.history') }}" class="lg-btn lg-btn-ghost !px-3 !py-2 text-xs">Riwayat Cuti</a>
                        <a href="{{ route('user.permission.history') }}" class="lg-btn lg-btn-ghost !px-3 !py-2 text-xs">Riwayat Izin</a>
                    </div>
                </div>

                <div class="grid grid-cols-1 gap-6 md:grid-cols-2">
                    <div>
                        <h3 class="mb-3 text-sm font-semibold text-slate-400">Cuti</h3>

                        @forelse ($leaveRequests as $leave)
                            <div class="flex items-center justify-between border-b border-white/10 py-3 last:border-0">
                                <div>
                                    <p class="text-sm font-semibold text-white">
                                        {{ $leave->start_date?->format('d M') }} - {{ $leave->end_date?->format('d M Y') }}
                                    </p>
                                    <p class="text-xs text-slate-400">{{ $leave->reason }}</p>
                                </div>

                                <span class="lg-badge
                                    {{ $leave->status === 'approved' ? 'lg-badge-success' : '' }}
                                    {{ $leave->status === 'pending' ? 'lg-badge-warning' : '' }}
                                    {{ $leave->status === 'rejected' ? 'lg-badge-danger' : '' }}">
                                    {{ ucfirst($leave->status) }}
                                </span>
                            </div>
                        @empty
                            <p class="text-sm text-slate-500">Belum ada pengajuan cuti.</p>
                        @endforelse
                    </div>

                    <div>
                        <h3 class="mb-3 text-sm font-semibold text-slate-400">Izin &amp; Sakit</h3>

                        @forelse ($permissionRequests as $request)
                            <div class="flex items-center justify-between border-b border-white/10 py-3 last:border-0">
                                <div>
                                    <p class="text-sm font-semibold text-white">
                                        {{ ucfirst($request->type) }} - {{ $request->date?->format('d M Y') }}
                                    </p>
                                    <p class="text-xs text-slate-400">{{ $request->reason }}</p>
                                </div>

                                <span class="lg-badge
                                    {{ $request->status === 'approved' ? 'lg-badge-success' : '' }}
                                    {{ $request->status === 'pending' ? 'lg-badge-warning' : '' }}
                                    {{ $request->status === 'rejected' ? 'lg-badge-danger' : '' }}">
                                    {{ ucfirst($request->status) }}
                                </span>
                            </div>
                        @empty
                            <p class="text-sm text-slate-500">Belum ada pengajuan izin/sakit.</p>
                        @endforelse
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

</body>
</html>
