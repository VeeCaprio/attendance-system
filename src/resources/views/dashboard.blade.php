<x-app-layout>
    <div class="lg-page max-w-4xl">
        <div class="lg-card p-8 sm:p-10">
            <p class="lg-eyebrow">Dashboard</p>
            <h1 class="lg-page-title">Selamat datang kembali</h1>
            <p class="lg-page-subtitle">Kamu berhasil masuk ke ruang kerja absensi.</p>

            <div class="mt-6 flex flex-wrap gap-3">
                <a href="{{ route('absen') }}" class="lg-btn lg-btn-primary">Buka dashboard absensi</a>
                <a href="{{ route('attendance.history') }}" class="lg-btn">Lihat riwayat</a>
            </div>
        </div>
    </div>
</x-app-layout>
