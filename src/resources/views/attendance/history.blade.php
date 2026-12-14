<x-app-layout>
    <div class="lg-page">
        <div class="mb-6 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
                <p class="lg-eyebrow">Attendance archive</p>
                <h1 class="lg-page-title">Riwayat Absensi</h1>
                <p class="lg-page-subtitle">Seluruh aktivitas kehadiran kamu, lengkap dengan foto bukti.</p>
            </div>

            <a href="{{ route('absen') }}" class="lg-btn w-fit">
                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"/>
                </svg>
                Kembali
            </a>
        </div>

        {{-- FILTER --}}
        <div class="lg-card mb-5 p-5">
            <form method="GET" action="{{ route('attendance.history') }}">
                <div class="grid grid-cols-1 gap-4 md:grid-cols-[1fr_1fr_auto] md:items-end">
                    <div>
                        <label for="start_date" class="lg-label">Dari tanggal</label>
                        <input
                            id="start_date"
                            type="date"
                            name="start_date"
                            value="{{ request('start_date') }}"
                            class="lg-input">
                    </div>

                    <div>
                        <label for="end_date" class="lg-label">Sampai tanggal</label>
                        <input
                            id="end_date"
                            type="date"
                            name="end_date"
                            value="{{ request('end_date') }}"
                            class="lg-input">
                    </div>

                    <div class="flex gap-2">
                        <button type="submit" class="lg-btn lg-btn-primary flex-1">Cari</button>
                        <a href="{{ route('attendance.history') }}" class="lg-btn">Reset</a>
                    </div>
                </div>
            </form>
        </div>

        {{-- TABLE --}}
        <div class="lg-card overflow-hidden">
            <div class="overflow-x-auto">
                <table class="lg-table">
                    <thead>
                        <tr>
                            <th>Tanggal</th>
                            <th>Shift</th>
                            <th>Masuk</th>
                            <th>Keluar</th>
                            <th>Durasi</th>
                            <th>Status</th>
                            <th>Foto</th>
                        </tr>
                    </thead>

                    <tbody>
                    @forelse($attendances as $attendance)
                        @php
                            $status = $attendance->status ?? 'hadir';

                            $badge = match($status) {
                                'leave' => 'lg-badge-violet',
                                'izin' => 'lg-badge-info',
                                'sakit' => 'lg-badge-danger',
                                'terlambat' => 'lg-badge-warning',
                                default => 'lg-badge-success',
                            };

                            $label = match($status) {
                                'leave' => 'Cuti',
                                'izin' => 'Izin',
                                'sakit' => 'Sakit',
                                'terlambat' => 'Terlambat',
                                default => 'Hadir',
                            };
                        @endphp

                        <tr>
                            <td class="whitespace-nowrap">{{ $attendance->created_at?->format('d M Y') ?? '-' }}</td>
                            <td>{{ $attendance->shift?->name ?? '-' }}</td>
                            <td class="whitespace-nowrap">{{ $attendance->check_in?->format('H:i') ?? '-' }}</td>
                            <td class="whitespace-nowrap">{{ $attendance->check_out?->format('H:i') ?? '-' }}</td>
                            <td class="whitespace-nowrap">
                                @if($attendance->work_duration)
                                    <span class="text-emerald-300">
                                        {{ floor($attendance->work_duration / 60) }} jam
                                        {{ $attendance->work_duration % 60 }} menit
                                    </span>
                                @else
                                    <span class="text-slate-500">-</span>
                                @endif
                            </td>
                            <td>
                                <span class="lg-badge {{ $badge }}">{{ $label }}</span>
                            </td>
                            <td>
                                <div class="flex flex-wrap gap-2">
                                    @if($attendance->photo)
                                        <a href="{{ asset('storage/'.$attendance->photo) }}" target="_blank" class="lg-badge lg-badge-info">
                                            Lihat Foto
                                        </a>
                                    @endif

                                    @if($attendance->check_out_photo)
                                        <a href="{{ asset('storage/'.$attendance->check_out_photo) }}" target="_blank" class="lg-badge lg-badge-violet">
                                            Foto Check-Out
                                        </a>
                                    @endif

                                    @if(! $attendance->photo && ! $attendance->check_out_photo)
                                        <span class="text-slate-500">-</span>
                                    @endif
                                </div>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="7">
                                <div class="lg-empty">
                                    <p class="font-medium text-slate-300">Belum ada data absensi.</p>
                                    <p class="mt-1 text-sm text-slate-500">Absensi yang kamu lakukan akan tercatat di sini.</p>
                                </div>
                            </td>
                        </tr>
                    @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</x-app-layout>
