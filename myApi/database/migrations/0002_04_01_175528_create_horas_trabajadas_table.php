<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up() {
        Schema::create('horas_trabajadas', function (Blueprint $table) {
            $table->id();
            $table->foreignId('alumno_id')->constrained('alumnos')->onDelete('cascade');
            $table->foreignId('plan_trabajo_id')->constrained('planes_trabajo')->onDelete('cascade');
            $table->date('fecha');
            $table->integer('horas');
            $table->timestamps();
        });
    }

    public function down() {
        Schema::dropIfExists('horas_trabajadas');
    }
};
