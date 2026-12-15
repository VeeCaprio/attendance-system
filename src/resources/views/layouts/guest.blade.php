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
    <body class="lg-body font-sans antialiased">
        <div class="lg-aurora" aria-hidden="true">
            <span></span>
            <span></span>
            <span></span>
        </div>

        <div class="lg-auth-shell">
            <div class="w-full max-w-md">
                <div class="mb-6 flex justify-center">
                    <a href="/" class="lg-auth-logo" aria-label="AttendanceSys">
                        <x-application-logo class="h-9 w-9 fill-current text-white" />
                    </a>
                </div>

                <div class="lg-card lg-auth-card">
                    {{ $slot }}
                </div>

                <p class="lg-auth-footer">&copy; {{ date('Y') }} AttendanceSys. Smart attendance, made simple.</p>
            </div>
        </div>
    </body>
</html>
