<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Shift;

class ShiftSeeder extends Seeder
{
    public function run(): void
    {
        Shift::updateOrCreate(
            [
                'name' => 'Shift Pagi',
            ],
            [
                'start_time' => '08:00:00',
                'end_time' => '16:00:00',
                'day_of_week' => 'Senin-Minggu',
                'late_tolerance' => 15,
            ]
        );


        Shift::updateOrCreate(
            [
                'name' => 'Shift Siang',
            ],
            [
                'start_time' => '13:00:00',
                'end_time' => '21:00:00',
                'day_of_week' => 'Senin-Minggu',
                'late_tolerance' => 15,
            ]
        );


        Shift::updateOrCreate(
            [
                'name' => 'Shift Malam',
            ],
            [
                'start_time' => '21:00:00',
                'end_time' => '05:00:00',
                'day_of_week' => 'Senin-Minggu',
                'late_tolerance' => 15,
            ]
        );
    }
}