<x-app-layout>
    <div class="lg-page max-w-5xl">
        <div class="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
                <p class="lg-eyebrow">Time off history</p>
                <h1 class="lg-page-title">Riwayat Pengajuan Cuti</h1>
                <p class="lg-page-subtitle">Semua pengajuan cuti dan statusnya dalam satu tempat.</p>
            </div>

            <div class="flex gap-2">
                <a href="{{ route('user.leave.create') }}" class="lg-btn lg-btn-primary">Ajukan cuti</a>
                <a href="{{ route('absen') }}" class="lg-btn">Kembali</a>
            </div>
        </div>

        <div class="lg-card p-4 sm:p-6">
            @forelse ($leaveRequests as $leave)
                <div class="flex flex-col gap-3 border-b border-white/10 py-4 last:border-0 sm:flex-row sm:items-center sm:justify-between">
                    <div class="min-w-0">
                        <p class="font-semibold text-white">
                            {{ $leave->start_date?->format('d M Y') }} — {{ $leave->end_date?->format('d M Y') }}
                        </p>
                        <p class="mt-1 text-sm text-slate-400">{{ $leave->reason }}</p>
                    </div>

                    @php
                        $leaveBadge = match ($leave->status) {
                            'approved' => 'lg-badge-success',
                            'pending' => 'lg-badge-warning',
                            'rejected' => 'lg-badge-danger',
                            default => '',
                        };
                    @endphp

                    <span class="lg-badge {{ $leaveBadge }} w-fit">{{ ucfirst($leave->status) }}</span>
                </div>
            @empty
                <div class="lg-empty">
                    <p class="font-medium text-slate-300">Belum ada pengajuan cuti.</p>
                    <p class="mt-1 text-sm text-slate-500">Pengajuan yang kamu kirim akan muncul di sini.</p>
                </div>
            @endforelse
        </div>
    </div>
</x-app-layout>
