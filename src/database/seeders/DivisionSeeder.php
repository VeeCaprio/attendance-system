<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DivisionSeeder extends Seeder
{
    public function run(): void
    {
        $divisions = [
            ['name' => 'HRD',         'description' => 'Human Resource Department'],
            ['name' => 'IT',          'description' => 'Information Technology'],
            ['name' => 'Finance',     'description' => 'Keuangan'],
            ['name' => 'Marketing',   'description' => 'Pemasaran'],
            ['name' => 'Operasional', 'description' => 'Divisi Operasional'],
        ];

        foreach ($divisions as $division) {
            DB::table('divisions')->insert([
                'name'        => $division['name'],
                'description' => $division['description'],
                'created_at'  => now(),
                'updated_at'  => now(),
            ]);
        }

        $this->command->info('Divisions berhasil ditambahkan!');
    }
}