<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $columns = [
            'check_in_latitude' => fn (Blueprint $table) => $table->decimal('check_in_latitude', 10, 8)->nullable(),
            'check_in_longitude' => fn (Blueprint $table) => $table->decimal('check_in_longitude', 11, 8)->nullable(),
            'check_in_accuracy' => fn (Blueprint $table) => $table->decimal('check_in_accuracy', 8, 2)->nullable(),
            'check_in_distance' => fn (Blueprint $table) => $table->decimal('check_in_distance', 10, 2)->nullable(),
            'check_in_mocked' => fn (Blueprint $table) => $table->boolean('check_in_mocked')->default(false),
            'check_out_photo' => fn (Blueprint $table) => $table->string('check_out_photo')->nullable(),
            'check_out_latitude' => fn (Blueprint $table) => $table->decimal('check_out_latitude', 10, 8)->nullable(),
            'check_out_longitude' => fn (Blueprint $table) => $table->decimal('check_out_longitude', 11, 8)->nullable(),
            'check_out_accuracy' => fn (Blueprint $table) => $table->decimal('check_out_accuracy', 8, 2)->nullable(),
            'check_out_distance' => fn (Blueprint $table) => $table->decimal('check_out_distance', 10, 2)->nullable(),
            'check_out_mocked' => fn (Blueprint $table) => $table->boolean('check_out_mocked')->default(false),
        ];

        foreach ($columns as $name => $definition) {
            if (Schema::hasColumn('attendances', $name)) {
                continue;
            }

            Schema::table('attendances', function (Blueprint $table) use ($definition) {
                $definition($table);
            });
        }
    }

    public function down(): void
    {
        $columns = [
            'check_in_latitude',
            'check_in_longitude',
            'check_in_accuracy',
            'check_in_distance',
            'check_in_mocked',
            'check_out_photo',
            'check_out_latitude',
            'check_out_longitude',
            'check_out_accuracy',
            'check_out_distance',
            'check_out_mocked',
        ];

        foreach ($columns as $column) {
            if (! Schema::hasColumn('attendances', $column)) {
                continue;
            }

            Schema::table('attendances', function (Blueprint $table) use ($column) {
                $table->dropColumn($column);
            });
        }
    }
};
