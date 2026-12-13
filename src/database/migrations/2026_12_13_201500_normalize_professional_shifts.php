<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * Standarkan master shift menjadi tiga shift profesional:
     * Pagi 08:00-16:00, Siang 13:00-21:00, Malam 21:00-05:00.
     *
     * Data lama yang terlanjur membuat satu baris per hari digabung menjadi
     * satu baris per shift. Relasi karyawan dan absensi dipindahkan ke baris
     * utama sebelum duplikat dihapus, sehingga data absensi lama tetap aman.
     */
    public function up(): void
    {
        $definitions = [
            'Shift Pagi' => ['08:00:00', '16:00:00'],
            'Shift Siang' => ['13:00:00', '21:00:00'],
            'Shift Malam' => ['21:00:00', '05:00:00'],
        ];

        $canonical = [];

        foreach ($definitions as $name => [$start, $end]) {
            $rows = DB::table('shifts')
                ->where('name', $name)
                ->orderBy('id')
                ->get(['id']);

            if ($rows->isEmpty()) {
                $id = (int) DB::table('shifts')->insertGetId([
                    'name' => $name,
                    'start_time' => $start,
                    'end_time' => $end,
                    'day_of_week' => null,
                    'late_tolerance' => 15,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            } else {
                $id = (int) $rows->first()->id;
                DB::table('shifts')->where('id', $id)->update([
                    'start_time' => $start,
                    'end_time' => $end,
                    'day_of_week' => null,
                    'late_tolerance' => 15,
                    'updated_at' => now(),
                ]);
            }

            $canonical[$name] = $id;

            $duplicates = $rows->pluck('id')
                ->map(fn ($value) => (int) $value)
                ->reject(fn (int $value) => $value === $id)
                ->values()
                ->all();

            if ($duplicates !== []) {
                $this->moveRelations($duplicates, $id);
                DB::table('shifts')->whereIn('id', $duplicates)->delete();
            }
        }

        // Setiap karyawan memiliki shift default yang valid.
        DB::table('employees')
            ->whereNull('shift_id')
            ->update(['shift_id' => $canonical['Shift Pagi']]);

        // Hapus shift lain di luar tiga shift standar.
        $keep = array_values($canonical);
        $extras = DB::table('shifts')
            ->whereNotIn('id', $keep)
            ->pluck('id')
            ->map(fn ($value) => (int) $value)
            ->all();

        if ($extras !== []) {
            $this->moveRelations($extras, $canonical['Shift Pagi']);
            DB::table('shifts')->whereIn('id', $extras)->delete();
        }
    }

    private function moveRelations(array $fromIds, int $toId): void
    {
        DB::table('employees')->whereIn('shift_id', $fromIds)->update(['shift_id' => $toId]);
        DB::table('attendances')->whereIn('shift_id', $fromIds)->update(['shift_id' => $toId]);
        DB::table('shift_user')->whereIn('shift_id', $fromIds)->update(['shift_id' => $toId]);
    }

    public function down(): void
    {
        // Normalisasi data tidak dibalik.
    }
};
