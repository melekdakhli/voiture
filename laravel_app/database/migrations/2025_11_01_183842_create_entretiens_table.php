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
        Schema::create('entretiens', function (Blueprint $table) {
            $table->id();
            $table->foreignId('vehicule_id')->constrained('voitures')->onDelete('cascade');
            $table->string('type_entretien'); // Vidange, Révision, Réparation, etc.
            $table->text('description')->nullable();
            $table->decimal('cout', 10, 2);
            $table->string('statut'); // Planifié, En cours, Terminé
            $table->date('date_entretien');
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('entretiens');
    }
};
