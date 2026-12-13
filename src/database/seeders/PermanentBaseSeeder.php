<?php

namespace Database\Seeders;

use App\Models\Division;
use App\Models\Employee;
use App\Models\Shift;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class PermanentBaseSeeder extends Seeder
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
        $user->assignRole('super_admin');

        $division = Division::updateOrCreate(
            ['name' => 'IT Department'],
            ['description' => 'Divisi IT']
        );

        $shiftPagi = Shift::updateOrCreate(
            ['name' => 'Shift Pagi'],
            [
                'day_of_week' => 'Monday',
                'start_time' => '08:00:00',
                'end_time' => '16:00:00',
                'late_tolerance' => 15,
            ]
        );

        Shift::updateOrCreate(
            ['name' => 'Shift Siang'],
            [
                'day_of_week' => 'Monday',
                'start_time' => '13:00:00',
                'end_time' => '21:00:00',
                'late_tolerance' => 15,
            ]
        );

        Shift::updateOrCreate(
            ['name' => 'Shift Malam'],
            [
                'day_of_week' => 'Monday',
                'start_time' => '21:00:00',
                'end_time' => '05:00:00',
                'late_tolerance' => 15,
            ]
        );

        Employee::updateOrCreate(
            ['user_id' => $user->id],
            [
                'division_id' => $division->id,
                'shift_id' => $shiftPagi->id,
                'name' => $user->name,
                'email' => $user->email,
                'phone' => '08123456789',
                'address' => 'Jakarta',
                'join_date' => now(),
                'is_active' => true,
            ]
        );
    }
}