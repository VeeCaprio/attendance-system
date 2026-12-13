<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Employee;
use App\Models\Division;
use App\Models\Shift;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Pastikan seluruh role dasar sudah ada sebelum assignRole dipanggil.
        // Tanpa ini, fresh migrate --seed akan gagal dengan RoleDoesNotExist.
        $this->call(RoleSeeder::class);

        // Buat division
        $division = Division::firstOrCreate(
            ['name' => 'IT'],
            ['description' => 'Divisi Teknologi Informasi']
        );

        // Buat shift
        $shift = Shift::firstOrCreate(
            ['name' => 'Shift Pagi'],
            [
                'start_time'     => '08:00:00',
                'end_time'       => '17:00:00',
                'late_tolerance' => 15,
            ]
        );

        // Buat user admin
        $admin = User::updateOrCreate(
            ['email' => 'admin@company.com'],
            [
                'name'     => 'Admin Sistem',
                'password' => Hash::make('admin123'),
            ]
        );
        $admin->assignRole('admin');

        // Buat employee untuk admin
        Employee::updateOrCreate(
            ['user_id' => $admin->id],
            [
                'division_id' => $division->id,
                'shift_id'    => $shift->id,
                'name'        => 'Admin Sistem',
                'email'       => 'admin@company.com',
                'phone'       => '08123456789',
                'address'     => 'Kantor Pusat',
                'join_date'   => now(),
                'is_active'   => true,
            ]
        );

        // Buat user karyawan
        $karyawan = User::updateOrCreate(
            ['email' => 'karyawan@company.com'],
            [
                'name'     => 'Karyawan Test',
                'password' => Hash::make('karyawan123'),
            ]
        );
        $karyawan->assignRole('karyawan');

        // Buat employee untuk karyawan
        Employee::updateOrCreate(
            ['user_id' => $karyawan->id],
            [
                'division_id' => $division->id,
                'shift_id'    => $shift->id,
                'name'        => 'Karyawan Test',
                'email'       => 'karyawan@company.com',
                'phone'       => '081234567890',
                'address'     => 'Kantor Cabang',
                'join_date'   => now(),
                'is_active'   => true,
            ]
        );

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

        $days = [
            'Monday',
            'Tuesday',
            'Wednesday',
            'Thursday',
            'Friday',
            'Saturday',
            'Sunday',
        ];

        foreach ($days as $day) {
            foreach ($shifts as $shift) {
                DB::table('shifts')->updateOrInsert(
                    [
                        'name' => $shift['name'],
                        'day_of_week' => $day,
                    ],
                    [
                        'start_time' => $shift['start_time'],
                        'end_time' => $shift['end_time'],
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]
                );
            }
        }

        $this->call([
            PermanentBaseSeeder::class,
        ]);
    }
}