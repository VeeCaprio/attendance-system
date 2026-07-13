<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AttendanceSys</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
        .glass { background: rgba(255,255,255,0.05); backdrop-filter: blur(12px); border: 1px solid rgba(255,255,255,0.08); }
        .glass-hover:hover { background: rgba(255,255,255,0.08); transition: all 0.2s; }
        .shift-active { border-left: 4px solid #22c55e; }
        .shift-upcoming { border-left: 4px solid #3b82f6; }
        .shift-expired { border-left: 4px solid #6b7280; }
        .btn-checkin { background: linear-gradient(135deg, #6366f1, #8b5cf6); transition: all 0.2s; }
        .btn-checkin:hover { transform: translateY(-1px); box-shadow: 0 8px 25px rgba(99,102,241,0.4); }
        .btn-checkout { background: linear-gradient(135deg, #f59e0b, #ef4444); transition: all 0.2s; }
        .btn-checkout:hover { transform: translateY(-1px); box-shadow: 0 8px 25px rgba(245,158,11,0.4); }
        .stat-card { transition: all 0.2s; }
        .stat-card:hover { transform: translateY(-2px); }
        .progress-bar { height: 4px; border-radius: 2px; background: rgba(255,255,255,0.1); }
        .progress-fill { height: 100%; border-radius: 2px; transition: width 0.5s ease; }
    </style>
</head>

<body class="min-h-screen text-white" style="background: linear-gradient(135deg, #0f0c29, #1a1a4e, #24243e);">

<div class="flex min-h-screen">

    {{-- SIDEBAR --}}
    <div class="w-64 min-h-screen glass p-6 flex flex-col" style="border-right: 1px solid rgba(255,255,255,0.08);">
        
        {{-- Logo --}}
        <div class="mb-10">
            <div class="flex items-center gap-3">
                <div class="w-9 h-9 rounded-xl flex items-center justify-center" style="background: linear-gradient(135deg, #6366f1, #8b5cf6);">
                    <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                    </svg>
                </div>
                <div>
                    <h1 class="text-sm font-bold text-white">AttendanceSys</h1>
                    <p class="text-xs text-gray-400">v1.0</p>
                </div>
            </div>
        </div>

        {{-- User Info --}}
        <div class="glass rounded-xl p-3 mb-8">
            <div class="flex items-center gap-3">
                <div class="w-9 h-9 rounded-full flex items-center justify-center text-sm font-bold" style="background: linear-gradient(135deg, #6366f1, #8b5cf6);">
                    {{ strtoupper(substr(auth()->user()->name, 0, 1)) }}
                </div>
                <div>
                    <p class="text-sm font-medium text-white">{{ auth()->user()->name }}</p>
                    <p class="text-xs text-gray-400">Employee</p>
                </div>
            </div>
        </div>

        {{-- Navigation --}}
       <nav class="space-y-1 flex-1">

    <a href="{{ route('absen') }}"
       class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-gray-300 glass-hover">
        Attendance
    </a>

    <a href="{{ route('user.leave.create') }}"
       class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-gray-300 glass-hover">
        Pengajuan Cuti
    </a>

    <a href="{{ route('user.permission.create') }}"
       class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-gray-300 glass-hover">
        Izin & Sakit
    </a>

    <a href="{{ route('attendance.history') }}"
       class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-gray-300 glass-hover">
        Riwayat Absensi
    </a>

    @if(auth()->user()->hasRole('super_admin'))

<a href="{{ route('employees.index') }}"
class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-gray-300 glass-hover">

Employees

</a>

@endif

</nav>

        {{-- Logout --}}
        <form action="{{ route('logout') }}" method="POST" class="mt-4">
            @csrf
            <button class="w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-red-400 glass-hover">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"/>
                </svg>
                Logout
            </button>
        </form>
    </div>

    {{-- MAIN CONTENT --}}
    <div class="flex-1 p-8 overflow-auto">

      {{-- HEADER --}}
<div class="flex justify-between items-start mb-8">
    <div>
        <h1 class="text-2xl font-bold text-white">Attendance Dashboard</h1>
        <p class="text-gray-400 text-sm mt-1">
            {{ now()->format('l, d F Y') }} · {{ now()->format('H:i') }} WIB
        </p>
    </div>

    <div class="glass px-4 py-2 rounded-xl text-sm text-gray-300">
        🗓 Week {{ now()->weekOfYear }}
    </div>
</div>

{{-- STATUS KEHADIRAN --}}
<div class="glass rounded-2xl p-6 mb-8 max-w-xl mx-auto">
    <h2 class="text-lg font-bold text-white mb-5">
        Status Kehadiran Hari Ini
    </h2>

    <div class="grid grid-cols-4 gap-3 mb-6">
        <a href="{{ route('absen') }}" class="rounded-xl bg-white/10 p-4 text-center hover:bg-white/20">
            <div class="text-2xl">📍</div>
            <div class="mt-2 text-xs font-semibold text-white">Absensi</div>
        </a>

        <a href="{{ route('user.leave.create') }}" class="rounded-xl bg-white/10 p-4 text-center hover:bg-white/20">
            <div class="text-2xl">💼</div>
            <div class="mt-2 text-xs font-semibold text-white">Cuti</div>
        </a>

        <a href="{{ route('user.permission.create') }}" class="rounded-xl bg-white/10 p-4 text-center hover:bg-white/20">
            <div class="text-2xl">🩺</div>
            <div class="mt-2 text-xs font-semibold text-white">Izin</div>
        </a>

        <a href="{{ route('attendance.history') }}" class="rounded-xl bg-white/10 p-4 text-center hover:bg-white/20">
            <div class="text-2xl">🗓️</div>
            <div class="mt-2 text-xs font-semibold text-white">Riwayat</div>
        </a>
    </div>

    <div class="glass rounded-2xl p-6 mb-8">
    <h2 class="text-lg font-bold text-white mb-4">
        Pengajuan Terbaru
    </h2>

    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div>
            <h3 class="text-sm font-semibold text-gray-400 mb-3">
                Cuti
            </h3>

            @forelse ($leaveRequests as $leave)
                <div class="flex items-center justify-between border-b border-white/10 py-3">
                    <div>
                        <p class="text-sm font-semibold text-white">
                            {{ $leave->start_date?->format('d M') }} - {{ $leave->end_date?->format('d M Y') }}
                        </p>
                        <p class="text-xs text-gray-400">
                            {{ $leave->reason }}
                        </p>
                    </div>

                    <span class="rounded-full px-3 py-1 text-xs font-semibold
                        {{ $leave->status === 'approved' ? 'bg-green-500/20 text-green-300' : '' }}
                        {{ $leave->status === 'pending' ? 'bg-yellow-500/20 text-yellow-300' : '' }}
                        {{ $leave->status === 'rejected' ? 'bg-red-500/20 text-red-300' : '' }}">
                        {{ ucfirst($leave->status) }}
                    </span>
                </div>
            @empty
                <p class="text-sm text-gray-500">
                    Belum ada pengajuan cuti.
                </p>
            @endforelse
        </div>

        <div>
            <h3 class="text-sm font-semibold text-gray-400 mb-3">
                Izin & Sakit
            </h3>

            @forelse ($permissionRequests as $request)
                <div class="flex items-center justify-between border-b border-white/10 py-3">
                    <div>
                        <p class="text-sm font-semibold text-white">
                            {{ ucfirst($request->type) }} - {{ $request->date?->format('d M Y') }}
                        </p>
                        <p class="text-xs text-gray-400">
                            {{ $request->reason }}
                        </p>
                    </div>

                    <span class="rounded-full px-3 py-1 text-xs font-semibold
                        {{ $request->status === 'approved' ? 'bg-green-500/20 text-green-300' : '' }}
                        {{ $request->status === 'pending' ? 'bg-yellow-500/20 text-yellow-300' : '' }}
                        {{ $request->status === 'rejected' ? 'bg-red-500/20 text-red-300' : '' }}">
                        {{ ucfirst($request->status) }}
                    </span>
                </div>
            @empty
                <p class="text-sm text-gray-500">
                    Belum ada pengajuan izin/sakit.
                </p>
            @endforelse
        </div>
    </div>
</div>

<div class="mb-8 flex gap-3">
    <a href="{{ route('user.leave.history') }}" class="rounded-lg bg-violet-600 px-4 py-2 text-sm font-semibold text-white">
        Riwayat Cuti
    </a>

    <a href="{{ route('user.permission.history') }}" class="rounded-lg bg-violet-600 px-4 py-2 text-sm font-semibold text-white">
        Riwayat Izin
    </a>
</div>

    @if ($todayAttendance)

         <div class="mb-3">
                <label class="mb-1 block text-xs text-gray-400">
                    Foto Selfie
                </label>

                <input
                    type="file"
                    name="photo"
                    accept="image/*"
                    capture="user"
                    class="w-full rounded-lg border border-white/10 bg-white/5 p-2 text-xs text-gray-300"
                >
            </div>
            
        <div class="grid grid-cols-3 gap-4 mb-6">
            <div>
                <p class="text-sm text-gray-400">Check In</p>
                <p class="text-2xl font-bold text-green-400">
                    {{ $todayAttendance->check_in?->format('H:i') ?? '-' }}
                </p>
            </div>

            <div>
                <p class="text-sm text-gray-400">Check Out</p>
                <p class="text-2xl font-bold text-blue-400">
                    {{ $todayAttendance->check_out?->format('H:i') ?? '-' }}
                </p>
            </div>

            <div>
                <p class="text-sm text-gray-400">Status</p>
                <p class="text-2xl font-bold {{ $todayAttendance->is_late ? 'text-yellow-400' : 'text-green-400' }}">
                    {{ $todayAttendance->is_late ? 'Terlambat' : 'Hadir' }}
                </p>
            </div>
        </div>

        @if (! $todayAttendance->check_out)
            <form method="POST" action="{{ route('check.out') }}">
                @csrf
                <input type="hidden" name="shift_id" value="{{ $todayAttendance->shift_id }}">

                <button class="w-full rounded-xl bg-red-500 px-5 py-3 font-bold text-white hover:bg-red-600">
                    CHECK OUT
                </button>
            </form>
        @else
            <div class="rounded-xl bg-green-500/20 px-5 py-3 text-center font-bold text-green-300">
                Absensi Hari Ini Selesai
            </div>
        @endif
    @else
        @php
            $activeShift = $shifts->first();
        @endphp

        <p class="mb-4 text-sm text-gray-400">
            Kamu belum melakukan check in hari ini.
        </p>

        @if ($activeShift)
    <form method="POST"
      action="{{ route('check.in') }}"
      enctype="multipart/form-data">

    @csrf

    <input type="hidden"
           name="shift_id"
           value="{{ $activeShift->id }}">

    <div class="mb-4">
        <label class="block mb-2 text-sm font-medium">
            Foto Selfie
        </label>

        <input
            type="file"
            name="photo"
            accept="image/*"
            capture="user"
            required
            class="block w-full rounded-lg border border-gray-600 bg-gray-800 p-2 text-sm text-white">
    </div>

    <button
        class="w-full rounded-xl bg-violet-600 px-5 py-3 font-bold text-white hover:bg-violet-700">
        CHECK IN
    </button>

</form>
@else
            <div class="rounded-xl bg-gray-500/20 px-5 py-3 text-center text-gray-400">
                Tidak ada shift hari ini.
            </div>
        @endif
    @endif
</div>

        {{-- FLASH MESSAGES --}}
        @if(session('success'))
            <div class="mb-6 flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium" style="background: rgba(34,197,94,0.15); border: 1px solid rgba(34,197,94,0.3); color: #86efac;">
                <svg class="w-4 h-4 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                </svg>
                {{ session('success') }}
            </div>
        @endif

        @if(session('error'))
            <div class="mb-6 flex items-center gap-3 px-4 py-3 rounded-xl text-sm font-medium" style="background: rgba(239,68,68,0.15); border: 1px solid rgba(239,68,68,0.3); color: #fca5a5;">
                <svg class="w-4 h-4 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"/>
                </svg>
                {{ session('error') }}
            </div>
        @endif

       {{-- STATISTIK BULANAN --}}
<div class="grid grid-cols-1 md:grid-cols-4 gap-4 mb-8">

    <div class="glass rounded-2xl p-5">
        <p class="text-gray-400 text-sm mb-2">
            Kehadiran Bulan Ini
        </p>

        <h2 class="text-4xl font-bold text-green-400">
            {{ $monthlyAttendance }}
        </h2>

        <p class="text-gray-500 text-sm mt-2">
            Hari hadir
        </p>
    </div>

    <div class="glass rounded-2xl p-5">
        <p class="text-gray-400 text-sm mb-2">
            Terlambat
        </p>

        <h2 class="text-4xl font-bold text-yellow-400">
            {{ $lateCount }}
        </h2>

        <p class="text-gray-500 text-sm mt-2">
            Kali
        </p>
    </div>

    <div class="glass rounded-2xl p-5">
        <p class="text-gray-400 text-sm mb-2">
            Cuti
        </p>

        <h2 class="text-4xl font-bold text-purple-400">
            {{ $leaveCount }}
        </h2>

        <p class="text-gray-500 text-sm mt-2">
            Hari
        </p>
    </div>

    <div class="glass rounded-2xl p-5">
        <p class="text-gray-400 text-sm mb-2">
            Sakit
        </p>

        <h2 class="text-4xl font-bold text-red-400">
            {{ $sickCount }}
        </h2>

        <p class="text-gray-500 text-sm mt-2">
            Hari
        </p>
    </div>

</div>

        {{-- SHIFT LIST --}}
        <div class="mb-3 flex items-center justify-between">
            <h2 class="text-sm font-semibold text-gray-300 uppercase tracking-wider">Today's Shifts</h2>
            <span class="text-xs text-gray-500">{{ now()->format('l') }}</span>
        </div>

       <div class="grid grid-cols-1 xl:grid-cols-3 gap-6 mt-8">

    {{-- RIWAYAT 7 HARI --}}
    <div class="glass rounded-2xl p-6">
        <div class="flex items-center justify-between mb-4">
            <h2 class="text-lg font-bold text-white">Riwayat 7 Hari Terakhir</h2>

            <a href="{{ route('attendance.history') }}" class="text-sm text-violet-400">
                Lihat Semua
            </a>
        </div>

        <div class="space-y-3">
            @forelse ($lastAttendances as $attendance)
                <div class="flex items-center justify-between border-b border-white/10 pb-3">
                    <div>
                        <p class="font-semibold text-white">
                            {{ $attendance->check_in?->format('d M Y') ?? $attendance->created_at?->format('d M Y') }}
                        </p>
                        <p class="text-sm text-gray-400">
                            {{ $attendance->check_in?->format('H:i') ?? '-' }}
                            -
                            {{ $attendance->check_out?->format('H:i') ?? '-' }}
                        </p>
                    </div>

                    <span class="rounded-full bg-green-500/20 px-3 py-1 text-xs text-green-300">
                        {{ ucfirst($attendance->status ?? 'Hadir') }}
                    </span>
                </div>
            @empty
                <p class="text-sm text-gray-400">Belum ada riwayat absensi.</p>
            @endforelse
        </div>
    </div>

    {{-- KALENDER --}}
    <div class="glass rounded-2xl p-6">
        <h2 class="text-lg font-bold text-white mb-4">
            Kalender Kehadiran
        </h2>

        <div class="grid grid-cols-7 gap-2 text-center text-sm">
            @for ($day = 1; $day <= $daysInMonth; $day++)
                @php
                    $items = $calendarAttendances->get($day);
                    $isToday = $day === $today;
                    $hasAttendance = $items && $items->count() > 0;
                    $isLate = $items?->where('is_late', true)->count() > 0;
                @endphp

                <div class="rounded-lg p-2
                    @if($isToday) bg-violet-600 text-white
                    @elseif($isLate) bg-yellow-500/20 text-yellow-300
                    @elseif($hasAttendance) bg-green-500/20 text-green-300
                    @else bg-white/5 text-gray-500
                    @endif">
                    {{ $day }}
                </div>
            @endfor
        </div>

        <div class="mt-4 flex flex-wrap gap-3 text-xs text-gray-400">
            <span>🟢 Hadir</span>
            <span>🟡 Terlambat</span>
            <span>🟣 Hari ini</span>
        </div>
    </div>

    {{-- PENGUMUMAN --}}
    <div class="glass rounded-2xl p-6">
        <h2 class="text-lg font-bold text-white mb-4">
            Pengumuman Terbaru
        </h2>

        <div class="space-y-4">
            @forelse ($announcements as $announcement)
                <div class="border-b border-white/10 pb-4">
                    <h3 class="font-semibold text-white">
                        {{ $announcement->title }}
                    </h3>

                    <p class="mt-1 text-sm text-gray-400">
                        {{ $announcement->content }}
                    </p>
                </div>
            @empty
                <p class="text-sm text-gray-400">
                    Belum ada pengumuman.
                </p>
            @endforelse
        </div>
    </div>

</div>
    </div>
</div>

        <a href="{{ route('attendance.history') }}" class="text-sm text-violet-400">
            Lihat Semua
        </a>
    </div>

    <div class="space-y-3">
        @forelse ($lastAttendances as $attendance)
            <div class="flex items-center justify-between border-b border-white/10 pb-3">
                <div>
                    <p class="font-semibold text-white">
                        {{ $attendance->check_in?->format('d M Y') }}
                    </p>
                    <p class="text-sm text-gray-400">
                        {{ $attendance->shift?->name ?? '-' }}
                    </p>
                </div>

                <div class="text-sm text-gray-300">
                    {{ $attendance->check_in?->format('H:i') ?? '-' }}
                    -
                    {{ $attendance->check_out?->format('H:i') ?? '-' }}
                </div>

                <span class="rounded-full px-3 py-1 text-xs font-semibold
                    {{ $attendance->is_late ? 'bg-yellow-500/20 text-yellow-300' : 'bg-green-500/20 text-green-300' }}">
                    @php
    $status = $attendance->status ?? 'present';

    $statusClasses = match ($status) {
        'present' => $attendance->is_late
            ? 'bg-yellow-500/20 text-yellow-300'
            : 'bg-green-500/20 text-green-300',
        'leave' => 'bg-violet-500/20 text-violet-300',
        'izin' => 'bg-blue-500/20 text-blue-300',
        'sakit' => 'bg-red-500/20 text-red-300',
        default => 'bg-gray-500/20 text-gray-300',
    };

    $statusLabel = match ($status) {
        'present' => $attendance->is_late ? 'Terlambat' : 'Hadir',
        'leave' => 'Cuti',
        'izin' => 'Izin',
        'sakit' => 'Sakit',
        default => ucfirst($status),
    };
@endphp

<span class="rounded-full px-3 py-1 text-xs font-semibold {{ $statusClasses }}">
    {{ $statusLabel }}
</span>
                </span>
            </div>
        @empty
            <p class="text-sm text-gray-400">
                Belum ada riwayat absensi.
            </p>
        @endforelse
    </div>
</div>

        <div class="space-y-3">
            @forelse($shifts as $shift)
            @php $attendance = $attendances[$shift->id] ?? null; @endphp

            <div class="glass rounded-2xl p-5
                @if($shift->time_status == 'active') shift-active
                @elseif($shift->time_status == 'upcoming') shift-upcoming
                @else shift-expired @endif">

                <div class="flex items-center justify-between">
                    {{-- LEFT: Shift Info --}}
                    <div class="flex items-center gap-4">
                        {{-- Icon --}}
                        <div class="w-11 h-11 rounded-xl flex items-center justify-center flex-shrink-0
                            @if($shift->time_status == 'active') bg-green-500/20
                            @elseif($shift->time_status == 'upcoming') bg-blue-500/20
                            @else bg-gray-500/20 @endif">
                            <svg class="w-5 h-5
                                @if($shift->time_status == 'active') text-green-400
                                @elseif($shift->time_status == 'upcoming') text-blue-400
                                @else text-gray-400 @endif"
                                fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                            </svg>
                        </div>

                        <div>
                            <div class="flex items-center gap-2 mb-1">
                                <h3 class="text-sm font-semibold text-white">{{ $shift->name }}</h3>
                                {{-- Status Badge --}}
                                @if($shift->time_status == 'active')
                                    <span class="text-xs px-2 py-0.5 rounded-full font-medium" style="background: rgba(34,197,94,0.2); color: #86efac;">● Active</span>
                                @elseif($shift->time_status == 'upcoming')
                                    <span class="text-xs px-2 py-0.5 rounded-full font-medium" style="background: rgba(59,130,246,0.2); color: #93c5fd;">● Upcoming</span>
                                @else
                                    <span class="text-xs px-2 py-0.5 rounded-full font-medium" style="background: rgba(107,114,128,0.2); color: #9ca3af;">● Expired</span>
                                @endif
                            </div>
                            <p class="text-sm text-gray-400">
                                🕐 {{ \Carbon\Carbon::parse($shift->start_time)->format('H:i') }} — {{ \Carbon\Carbon::parse($shift->end_time)->format('H:i') }}
                            </p>
                        </div>
                    </div>

                    {{-- RIGHT: Action + Info --}}
                    <div class="flex items-center gap-4">
                        {{-- Attendance Info --}}
                        @if($attendance)
                            <div class="text-right text-xs text-gray-400">
                                <div class="flex items-center gap-1 justify-end">
                                    <svg class="w-3 h-3 text-green-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 16l-4-4m0 0l4-4m-4 4h14"/>
                                    </svg>
                                    <span>Masuk {{ \Carbon\Carbon::parse($attendance->check_in)->format('H:i') }}</span>
                                </div>
                                @if($attendance->check_out)
                                    <div class="flex items-center gap-1 justify-end mt-0.5">
                                        <svg class="w-3 h-3 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7l5 5m0 0l-5 5m5-5H6"/>
                                        </svg>
                                        <span>Keluar {{ \Carbon\Carbon::parse($attendance->check_out)->format('H:i') }}</span>
                                    </div>
                                    @if($attendance->work_duration)
                                        <div class="mt-0.5 text-gray-500">
                                            ⏱ {{ floor($attendance->work_duration / 60) }}j {{ $attendance->work_duration % 60 }}m
                                        </div>
                                    @endif
                                @endif
                                <div class="mt-1">
                                    <span class="px-2 py-0.5 rounded-full text-xs font-medium
                                        {{ $attendance->status == 'terlambat' ? 'bg-red-500/20 text-red-300' : 'bg-green-500/20 text-green-300' }}">
                                        {{ ucfirst($attendance->status) }}
                                        @if($attendance->is_late && $attendance->late_duration > 0)
                                            (+{{ $attendance->late_duration }}m)
                                        @endif
                                    </span>
                                </div>
                            </div>
                        @endif

                        {{-- Button --}}
                        @if(!$attendance)
                            @if($shift->can_attend)
                               <form method="POST"
                                    action="{{ route('check.in') }}"
                                    enctype="multipart/form-data">

                                    @csrf

                                    <input type="hidden"
                                        name="shift_id"
                                        value="{{ $shift->id }}">

                                    <input
                                        type="file"
                                        name="photo"
                                        accept="image/*"
                                        capture="user"
                                        required
                                        class="mb-3 block w-full rounded-lg border border-gray-600 bg-gray-800 p-2 text-sm text-white">

                                    <button class="btn-checkin text-white text-sm font-medium px-5 py-2.5 rounded-xl flex items-center gap-2">
                                        Check In
                                    </button>

                                </form>
                            @else
                                <button disabled class="text-gray-500 text-sm font-medium px-5 py-2.5 rounded-xl cursor-not-allowed" style="background: rgba(107,114,128,0.15); border: 1px solid rgba(107,114,128,0.2);">
                                    Not Available
                                </button>
                            @endif
                        @elseif($attendance && !$attendance->check_out)
                           <form method="POST"
                                action="{{ route('check.out') }}"
                                enctype="multipart/form-data">

                                @csrf

                                <input type="hidden"
                                    name="shift_id"
                                    value="{{ $shift->id }}">

                                <input
                                    type="file"
                                    name="photo"
                                    accept="image/*"
                                    capture="user"
                                    class="mb-3 block w-full rounded-lg border border-gray-600 bg-gray-800 p-2 text-sm text-white">

                                <button class="btn-checkout text-white text-sm font-medium px-5 py-2.5 rounded-xl">
                                    Check Out
                                </button>

                            </form>
                        @else
                            <div class="flex items-center gap-2 text-green-400 text-sm font-medium">
                                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                                </svg>
                                Selesai
                            </div>
                        @endif
                    </div>
                </div>
            </div>
            @empty
            <div class="glass rounded-2xl p-12 text-center">
                <div class="w-16 h-16 rounded-2xl flex items-center justify-center mx-auto mb-4" style="background: rgba(99,102,241,0.1);">
                    <svg class="w-8 h-8 text-indigo-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                    </svg>
                </div>
                <p class="text-gray-400 font-medium">No shifts available today</p>
                <p class="text-gray-500 text-sm mt-1">Enjoy your day off! 🎉</p>
            </div>
            @endforelse
        </div>
    </div>
</div>

</body>
</html>