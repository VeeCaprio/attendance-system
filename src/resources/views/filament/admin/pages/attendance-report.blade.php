<x-filament-panels::page>
    <div class="mb-4 grid grid-cols-1 gap-4 md:grid-cols-3">
        <div>
            <label class="text-sm font-medium">
                Bulan
            </label>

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
            <label class="text-sm font-medium">
                Tahun
            </label>

            <select
                wire:model.live="year"
                class="mt-1 w-full rounded-lg border-gray-300 dark:border-gray-700 dark:bg-gray-900"
            >
                @foreach (range(now()->year - 3, now()->year + 1) as $y)
                    <option value="{{ $y }}">
                        {{ $y }}
                    </option>
                @endforeach
            </select>
        </div>

        <div class="flex items-end gap-2">
            <x-filament::button
                wire:click="exportCsv"
                icon="heroicon-o-arrow-down-tray"
            >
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

    <div class="overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm dark:border-gray-800 dark:bg-gray-900">
        <table class="w-full text-sm">
            <thead class="bg-gray-50 dark:bg-gray-800">
                <tr>
                    <th class="px-4 py-3 text-left">Pegawai</th>
                    <th class="px-4 py-3 text-left">Hadir</th>
                    <th class="px-4 py-3 text-left">Terlambat</th>
                    <th class="px-4 py-3 text-left">Cuti</th>
                    <th class="px-4 py-3 text-left">Izin</th>
                    <th class="px-4 py-3 text-left">Sakit</th>
                </tr>
            </thead>

            <tbody>
                @forelse ($this->report as $employee)
                    <tr class="border-t border-gray-200 dark:border-gray-800">
                        <td class="px-4 py-3 font-medium">
                            {{ $employee->name }}
                        </td>
                        <td class="px-4 py-3">{{ $employee->hadir_count }}</td>
                        <td class="px-4 py-3">{{ $employee->terlambat_count }}</td>
                        <td class="px-4 py-3">{{ $employee->cuti_count }}</td>
                        <td class="px-4 py-3">{{ $employee->izin_count }}</td>
                        <td class="px-4 py-3">{{ $employee->sakit_count }}</td>
                    </tr>
                @empty
                    <tr>
                        <td colspan="6" class="px-4 py-6 text-center text-gray-500">
                            Belum ada data laporan.
                        </td>
                    </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</x-filament-panels::page>