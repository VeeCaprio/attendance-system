<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class FixAttendancesTableStructure extends Migration
{
    public function up(): void
    {
        Schema::table('attendances', function (Blueprint $table) {

            if (!Schema::hasColumn('attendances', 'employee_id')) {
                $table->foreignId('employee_id')->constrained()->cascadeOnDelete();
            }

            if (!Schema::hasColumn('attendances', 'shift_id')) {
                $table->foreignId('shift_id')->constrained()->cascadeOnDelete();
            }

            if (!Schema::hasColumn('attendances', 'status')) {
                $table->enum('status', ['hadir', 'izin', 'alpha', 'telat'])->default('hadir');
            }

            if (!Schema::hasColumn('attendances', 'check_in')) {
                $table->timestamp('check_in')->nullable();
            }

            if (!Schema::hasColumn('attendances', 'check_out')) {
                $table->timestamp('check_out')->nullable();
            }

            if (!Schema::hasColumn('attendances', 'photo')) {
                $table->string('photo')->nullable();
            }
        });
    }

    public function down(): void
    {
        // kosong aja biar aman
    }
}