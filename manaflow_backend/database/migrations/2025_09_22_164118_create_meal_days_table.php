<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('meal_days', function (Blueprint $table) {
            $table->id();
            $table->unsignedTinyInteger('day_number'); // 1..30
            $table->string('label')->nullable(); // e.g., Week 1 - Day 1 (Mon)
            $table->timestamps();
            $table->unique('day_number');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('meal_days');
    }
};
