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
        Schema::create('alumno_plan_trabajo', function (Blueprint $table) {
            $table->id();
            $table->foreignId('alumno_id')->constrained('alumnos')->onDelete('cascade');
            $table->foreignId('plan_trabajo_id')->constrained('plan_trabajo')->onDelete('cascade');
            $table->integer('horas_completadas')->default(0);
            $table->date('fecha_inicio');
            $table->date('fecha_fin');
            $table->timestamps();
            
            // Evita duplicados
            $table->unique(['alumno_id', 'plan_trabajo_id']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('alumno_plan_trabajo');
    }
};
