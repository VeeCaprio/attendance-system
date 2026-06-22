<?php

namespace Database\Seeders;

use App\Models\Attendance;
use App\Models\Division;
use App\Models\Employee;
use App\Models\Shift;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DemoAttendanceSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::updateOrCreate(
            ['email' => 'admin@admin.com'],
            [
                'name' => 'Admin',
                'password' => Hash::make('12345678'),
            ]
        );

        $division = Division::updateOrCreate(
            ['name' => 'IT Department'],
            [
                'description' => 'Divisi Teknologi Informasi',
            ]
        );

        $shift = Shift::updateOrCreate(
            ['name' => 'Shift Pagi'],
            [
                'start_time' => '08:00:00',
                'end_time' => '16:00:00',
                'late_tolerance' => 15,
            ]
        );

        $employee = Employee::updateOrCreate(
            ['email' => 'admin@admin.com'],
            [
                'division_id' => $division->id,
                'shift_id' => $shift->id,
                'name' => 'Vramudhia Egy Pratama',
                'phone' => '08123456789',
                'address' => 'Jakarta',
                'join_date' => now()->subMonths(3),
                'is_active' => true,
            ]
        );

        for ($i = 6; $i >= 0; $i--) {
            $date = Carbon::today()->subDays($i);

            Attendance::updateOrCreate(
                [
                    'employee_id' => $employee->id,
                    'created_at' => $date->copy()->setTime(8, 0),
                ],
                [
                    'user_id' => $user->id,
                    'check_in' => $date->copy()->setTime(8, $i === 0 ? 20 : 0),
                    'check_out' => $date->copy()->setTime(16, 0),
                    'is_late' => $i === 0,
                    'updated_at' => now(),
                ]
            );
        }
    }
}