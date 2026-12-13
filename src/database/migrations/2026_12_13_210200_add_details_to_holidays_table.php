<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasColumn('holidays', 'name')) {
            Schema::table('holidays', function (Blueprint $table) {
                $table->string('name')->nullable()->after('id');
            });
        }

        if (! Schema::hasColumn('holidays', 'date')) {
            Schema::table('holidays', function (Blueprint $table) {
                $table->date('date')->nullable()->after('name');
            });
        }

        if (! Schema::hasColumn('holidays', 'description')) {
            Schema::table('holidays', function (Blueprint $table) {
                $table->text('description')->nullable()->after('date');
            });
        }

        DB::table('holidays')
            ->whereNull('name')
            ->update(['name' => 'Hari Libur']);
    }

    public function down(): void
    {
        foreach (['description', 'date', 'name'] as $column) {
            if (! Schema::hasColumn('holidays', $column)) {
                continue;
            }

            Schema::table('holidays', function (Blueprint $table) use ($column) {
                $table->dropColumn($column);
            });
        }
    }
};
