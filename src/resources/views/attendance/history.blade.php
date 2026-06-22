<x-app-layout>
    <div class="min-h-screen bg-gray-950 py-10">
        <div class="mx-auto max-w-6xl px-4">

            <div class="rounded-2xl border border-gray-800 bg-gray-900 p-6 text-white">
                <h1 class="mb-6 text-xl font-bold">
                    Riwayat Absensi
                </h1>

                <table class="w-full">
                    <thead>
                        <tr class="border-b border-gray-700">
                            <th class="py-2 text-left">Tanggal</th>
                            <th class="py-2 text-left">Shift</th>
                            <th class="py-2 text-left">Masuk</th>
                            <th class="py-2 text-left">Keluar</th>
                            <th class="py-2 text-left">Status</th>
                        </tr>
                    </thead>

                    <tbody>
    @forelse($attendances as $attendance)
        @php
            $status = $attendance->status ?? 'hadir';

            $badge = match($status) {
                'leave' => 'bg-violet-500/20 text-violet-300',
                'izin' => 'bg-blue-500/20 text-blue-300',
                'sakit' => 'bg-red-500/20 text-red-300',
                'terlambat' => 'bg-yellow-500/20 text-yellow-300',
                default => 'bg-green-500/20 text-green-300',
            };

            $label = match($status) {
                'leave' => 'Cuti',
                'izin' => 'Izin',
                'sakit' => 'Sakit',
                'terlambat' => 'Terlambat',
                default => 'Hadir',
            };
        @endphp

        <tr class="border-b border-gray-800">
            <td class="py-2">
                {{ $attendance->check_in?->format('d M Y') ?? $attendance->created_at?->format('d M Y') }}
            </td>

            <td class="py-2">
                {{ $attendance->shift?->name ?? '-' }}
            </td>

            <td class="py-2">
                {{ $attendance->check_in?->format('H:i') ?? '-' }}
            </td>

            <td class="py-2">
                {{ $attendance->check_out?->format('H:i') ?? '-' }}
            </td>

            <td class="py-2">
                <span class="rounded-full px-3 py-1 text-xs {{ $badge }}">
                    {{ $label }}
                </span>
            </td>
        </tr>
    @empty
        <tr>
            <td colspan="5" class="py-4 text-center text-gray-400">
                Belum ada data absensi
            </td>
        </tr>
    @endforelse
</tbody>
                </table>

            </div>

        </div>
    </div>
</x-app-layout>