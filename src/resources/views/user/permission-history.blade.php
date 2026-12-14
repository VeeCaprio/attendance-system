<x-app-layout>
    <div class="lg-page max-w-5xl">
        <div class="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
                <p class="lg-eyebrow">Permit history</p>
                <h1 class="lg-page-title">Riwayat Izin &amp; Sakit</h1>
                <p class="lg-page-subtitle">Pantau status pengajuan izin dan sakit kamu.</p>
            </div>

            <div class="flex gap-2">
                <a href="{{ route('user.permission.create') }}" class="lg-btn lg-btn-primary">Ajukan izin</a>
                <a href="{{ route('absen') }}" class="lg-btn">Kembali</a>
            </div>
        </div>

        <div class="lg-card p-4 sm:p-6">
            @forelse ($permissionRequests as $request)
                <div class="flex flex-col gap-3 border-b border-white/10 py-4 last:border-0 sm:flex-row sm:items-center sm:justify-between">
                    <div class="min-w-0">
                        <p class="font-semibold text-white">
                            {{ ucfirst($request->type) }} — {{ $request->date?->format('d M Y') }}
                        </p>
                        <p class="mt-1 text-sm text-slate-400">{{ $request->reason }}</p>
                    </div>

                    @php
                        $permissionBadge = match ($request->status) {
                            'approved' => 'lg-badge-success',
                            'pending' => 'lg-badge-warning',
                            'rejected' => 'lg-badge-danger',
                            default => '',
                        };
                    @endphp

                    <span class="lg-badge {{ $permissionBadge }} w-fit">{{ ucfirst($request->status) }}</span>
                </div>
            @empty
                <div class="lg-empty">
                    <p class="font-medium text-slate-300">Belum ada pengajuan izin atau sakit.</p>
                    <p class="mt-1 text-sm text-slate-500">Pengajuan yang kamu kirim akan muncul di sini.</p>
                </div>
            @endforelse
        </div>
    </div>
</x-app-layout>
