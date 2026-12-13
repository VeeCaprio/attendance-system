<?php

namespace Database\Seeders;

use App\Models\Shift;
use Illuminate\Database\Seeder;

class CleanShiftSeeder extends Seeder
{
    public function run(): void
    {
        $shifts = [
            [
                'name' => 'Shift Pagi',
                'start_time' => '08:00:00',
                'end_time' => '16:00:00',
            ],
            [
                'name' => 'Shift Siang',
                'start_time' => '13:00:00',
                'end_time' => '21:00:00',
            ],
            [
                'name' => 'Shift Malam',
                'start_time' => '21:00:00',
                'end_time' => '05:00:00',
            ],
        ];

        foreach ($shifts as $item) {
            Shift::updateOrCreate(
                ['name' => $item['name']],
                [
                    'start_time' => $item['start_time'],
                    'end_time' => $item['end_time'],
                    'late_tolerance' => 15,
                ]
            );
        }
    }
}
