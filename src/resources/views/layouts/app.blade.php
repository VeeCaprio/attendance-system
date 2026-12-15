<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}" class="dark">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="csrf-token" content="{{ csrf_token() }}">

        <title>{{ config('app.name', 'AttendanceSys') }}</title>

        <link rel="preconnect" href="https://fonts.bunny.net">
        <link href="https://fonts.bunny.net/css?family=inter:400,500,600,700,800&display=swap" rel="stylesheet" />

        @vite(['resources/css/app.css', 'resources/js/app.js'])
        <link rel="stylesheet" href="{{ asset('css/liquid-glass.css') }}?v={{ filemtime(public_path('css/liquid-glass.css')) }}">
    </head>
    <body class="lg-body lg-app font-sans antialiased">
        <div class="lg-aurora" aria-hidden="true">
            <span></span>
            <span></span>
            <span></span>
        </div>

        <div class="lg-shell">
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
                    <a href="{{ route('absen') }}"
                       class="lg-nav-link {{ request()->routeIs('absen') ? 'active' : '' }}">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6"/>
                        </svg>
                        Dashboard
                    </a>

                    <a href="{{ route('attendance.history') }}"
                       class="lg-nav-link {{ request()->routeIs('attendance.history') ? 'active' : '' }}">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                        </svg>
                        Riwayat Absensi
                    </a>

                    <a href="{{ route('user.leave.create') }}"
                       class="lg-nav-link {{ request()->routeIs('user.leave.*') ? 'active' : '' }}">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                        </svg>
                        Pengajuan Cuti
                    </a>

                    <a href="{{ route('user.permission.create') }}"
                       class="lg-nav-link {{ request()->routeIs('user.permission.*') ? 'active' : '' }}">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"/>
                        </svg>
                        Izin &amp; Sakit
                    </a>

                    <a href="{{ route('profile.edit') }}"
                       class="lg-nav-link {{ request()->routeIs('profile.*') ? 'active' : '' }}">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                        </svg>
                        Profil
                    </a>

                    @if(auth()->user()->hasRole('super_admin'))
                        <a href="{{ route('employees.index') }}"
                           class="lg-nav-link {{ request()->routeIs('employees.*') ? 'active' : '' }}">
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

            <div class="lg-main">
                <header class="lg-topbar">
                    <div>
                        <p class="lg-eyebrow">Employee Workspace</p>
                        <p class="lg-topbar-title">{{ now()->format('l, d F Y') }}</p>
                    </div>
                    <div class="flex items-center gap-3">
                        <span class="lg-pill hidden sm:inline-flex">
                            <span class="lg-pill-dot"></span>
                            {{ now()->format('H:i') }} WIB
                        </span>
                        <div class="lg-avatar">{{ strtoupper(substr(auth()->user()->name, 0, 1)) }}</div>
                    </div>
                </header>

                <main class="lg-content">
                    @isset($header)
                        <div class="lg-page-header">
                            {{ $header }}
                        </div>
                    @endisset

                    {{ $slot }}
                </main>
            </div>
        </div>
    </body>
</html>
