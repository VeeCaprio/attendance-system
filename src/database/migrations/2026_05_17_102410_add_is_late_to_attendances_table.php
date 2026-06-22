<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        // 1. Pastikan kolom check_in ada
        if (!Schema::hasColumn('attendances', 'check_in')) {
            Schema::table('attendances', function (Blueprint $table) {
                $table->timestamp('check_in')->nullable();
            });
        }

        // 2. Pindahin data dari date ke check_in
        if (Schema::hasColumn('attendances', 'date')) {
            DB::table('attendances')
                ->whereNull('check_in')
                ->update([
                    'check_in' => DB::raw("CONCAT(date, ' 00:00:00')")
                ]);
        }

        // 3. Hapus kolom date
        if (Schema::hasColumn('attendances', 'date')) {
            Schema::table('attendances', function (Blueprint $table) {
                $table->dropColumn('date');
            });
        }

        // 4. Tambah is_late kalau belum ada
        if (!Schema::hasColumn('attendances', 'is_late')) {
            Schema::table('attendances', function (Blueprint $table) {
                $table->boolean('is_late')->default(false)->after('status');
            });
        }
    }

    public function down(): void
    {
        Schema::table('attendances', function (Blueprint $table) {

            if (!Schema::hasColumn('attendances', 'date')) {
                $table->date('date')->nullable();
            }

            if (Schema::hasColumn('attendances', 'is_late')) {
                $table->dropColumn('is_late');
            }
        });
    }
};