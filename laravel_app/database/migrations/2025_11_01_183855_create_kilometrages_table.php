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
        Schema::create('kilometrages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('vehicule_id')->constrained('voitures')->onDelete('cascade');
            $table->decimal('kilometrage_actuel', 10, 0);
            $table->date('date_enregistrement');
            $table->text('notes')->nullable();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('kilometrages');
    }
};
