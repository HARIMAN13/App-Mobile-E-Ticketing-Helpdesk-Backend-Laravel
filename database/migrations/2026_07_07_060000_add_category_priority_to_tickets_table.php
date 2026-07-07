<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('tickets', function (Blueprint $table) {
            $table->enum('category', ['hardware', 'software', 'jaringan', 'akun', 'lainnya'])->default('lainnya')->after('description');
            $table->enum('priority', ['rendah', 'sedang', 'tinggi', 'mendesak'])->default('sedang')->after('category');
        });
    }

    public function down(): void
    {
        Schema::table('tickets', function (Blueprint $table) {
            $table->dropColumn(['category', 'priority']);
        });
    }
};
