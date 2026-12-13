<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('office_settings')) {
            Schema::create('office_settings', function (Blueprint $table) {
                $table->id();
                $table->string('name')->default('Kantor Pusat');
                $table->text('address')->nullable();
                $table->decimal('latitude', 10, 8)->nullable();
                $table->decimal('longitude', 11, 8)->nullable();
                $table->unsignedInteger('radius_meters')->default(100);
                $table->unsignedInteger('max_accuracy_meters')->default(100);
                $table->boolean('enforce_geofence')->default(false);
                $table->timestamps();
            });
        }

        // Satu baris pengaturan dipakai sebagai konfigurasi kantor aktif.
        if (DB::table('office_settings')->count() === 0) {
            DB::table('office_settings')->insert([
                'name' => 'Kantor Pusat',
                'address' => null,
                'latitude' => null,
                'longitude' => null,
                'radius_meters' => 100,
                'max_accuracy_meters' => 100,
                'enforce_geofence' => false,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('office_settings');
    }
};
