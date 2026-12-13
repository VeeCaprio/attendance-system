<x-filament-panels::page>
    <div class="mb-4 grid grid-cols-1 gap-4 md:grid-cols-4">
        <div>
            <label class="text-sm font-medium">Bulan</label>
            <select
                wire:model.live="month"
                class="mt-1 w-full rounded-lg border-gray-300 dark:border-gray-700 dark:bg-gray-900"
            >
                @foreach (range(1, 12) as $m)
                    <option value="{{ $m }}">
                        {{ \Carbon\Carbon::create()->month($m)->translatedFormat('F') }}
                    </option>
                @endforeach
            </select>
        </div>

        <div>
            <label class="text-sm font-medium">Tahun</label>
            <select
                wire:model.live="year"
                class="mt-1 w-full rounded-lg border-gray-300 dark:border-gray-700 dark:bg-gray-900"
            >
                @foreach (range(now()->year - 3, now()->year + 1) as $y)
                    <option value="{{ $y }}">{{ $y }}</option>
                @endforeach
            </select>
        </div>

        <div class="flex items-end gap-2 md:col-span-2">
            <x-filament::button wire:click="exportCsv" icon="heroicon-o-arrow-down-tray">
                Export CSV
            </x-filament::button>

            <x-filament::button
                wire:click="exportPdf"
                color="danger"
                icon="heroicon-o-document-arrow-down"
            >
                Export PDF
            </x-filament::button>
        </div>
    </div>

    <div class="mb-4 rounded-xl border border-gray-200 bg-white p-4 text-sm shadow-sm dark:border-gray-800 dark:bg-gray-900">
        <div class="grid grid-cols-2 gap-3 md:grid-cols-4">
            <div>
                <div class="text-gray-500">Periode</div>
                <div class="font-semibold">
                    {{ \Carbon\Carbon::parse($this->report['period']['start'])->translatedFormat('d M Y') }}
                    -
                    {{ \Carbon\Carbon::parse($this->report['period']['end'])->translatedFormat('d M Y') }}
                </div>
            </div>
            <div>
                <div class="text-gray-500">Hari Kerja</div>
                <div class="font-semibold">{{ $this->report['working_days'] }} hari</div>
            </div>
            <div>
                <div class="text-gray-500">Karyawan Aktif</div>
                <div class="font-semibold">{{ $this->report['totals']['employees'] }} orang</div>
            </div>
            <div>
                <div class="text-gray-500">Total Terlambat</div>
                <div class="font-semibold">{{ $this->report['totals']['late'] }} kejadian</div>
            </div>
        </div>
    </div>

    <div class="overflow-x-auto rounded-xl border border-gray-200 bg-white shadow-sm dark:border-gray-800 dark:bg-gray-900">
        <table class="w-full min-w-[980px] text-sm">
            <thead class="bg-gray-50 dark:bg-gray-800">
                <tr>
                    <th class="px-4 py-3 text-left">Pegawai</th>
                    <th class="px-4 py-3 text-left">Divisi</th>
                    <th class="px-4 py-3 text-left">Hadir</th>
                    <th class="px-4 py-3 text-left">Terlambat</th>
                    <th class="px-4 py-3 text-left">Cuti</th>
                    <th class="px-4 py-3 text-left">Izin/Sakit</th>
                    <th class="px-4 py-3 text-left">Alpha</th>
                    <th class="px-4 py-3 text-left">Jam Kerja</th>
                    <th class="px-4 py-3 text-left">Kehadiran</th>
                </tr>
            </thead>

            <tbody>
                @forelse ($this->report['employees'] as $employee)
                    <tr class="border-t border-gray-200 dark:border-gray-800">
                        <td class="px-4 py-3 font-medium">
                            {{ $employee['name'] }}
                            <div class="text-xs text-gray-500">{{ $employee['email'] }}</div>
                        </td>
                        <td class="px-4 py-3">{{ $employee['division'] ?? '-' }}</td>
                        <td class="px-4 py-3">{{ $employee['present'] }}</td>
                        <td class="px-4 py-3">{{ $employee['late'] }}</td>
                        <td class="px-4 py-3">{{ $employee['leave'] }}</td>
                        <td class="px-4 py-3">{{ $employee['permission'] }}</td>
                        <td class="px-4 py-3">{{ $employee['absent'] }}</td>
                        <td class="px-4 py-3">{{ round($employee['work_minutes'] / 60, 1) }} jam</td>
                        <td class="px-4 py-3">{{ $employee['attendance_rate'] }}%</td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="9" class="px-4 py-6 text-center text-gray-500">
                            Belum ada data laporan.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</x-filament-panels::page>
