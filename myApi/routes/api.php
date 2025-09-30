<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AlumnoController;
use App\Http\Controllers\API\PlanTrabajoController as APIPlanTrabajoController;
use App\Http\Controllers\DepartamentoController;
use App\Http\Controllers\AreaController;
use App\Http\Controllers\HoraTrabajadaController;
use App\Http\Controllers\UserController;
use App\Http\Controllers\PlanTrabajoController;
use App\Http\Controllers\HoraTrabajoController;

// 📌 Ruta para registrar alumnos con usuario
Route::post('/registro-alumno', [UserController::class, 'registerAlumno']);

//Api para alumnos
Route::get('/alumnos', [AlumnoController::class, 'index']); //Obtener todos los alumnos
Route::get('/alumnos/{id}', [AlumnoController::class, 'show']); //Obtener un alumno por su ID
Route::post('/alumnos', [AlumnoController::class, 'store']); //Crear un nuevo alumno
Route::put('/alumnos/{id}', [AlumnoController::class, 'update']); //Actualizar los datos de un alumno
Route::delete('/alumnos/{id}', [AlumnoController::class, 'destroy']); //Eliminar un alumno
Route::get('alumnos/{alumno}/progreso', [AlumnoController::class, 'progresoHoras']);
Route::get('/alumnos/{alumno}/horas-por-mes', [AlumnoController::class, 'horasPorMes'])->middleware('auth:sanctum');

//Api para departamentos
Route::get('/departamentos', [DepartamentoController::class, 'index']); //Obtener todos los alumnos
Route::get('/departamentos/{id}', [DepartamentoController::class, 'show']); //Obtener un alumno por su ID
Route::post('/departamentos', [DepartamentoController::class, 'store']); //Crear un nuevo alumno
Route::put('/departamentos/{id}', [DepartamentoController::class, 'update']); //Actualizar los datos de un alumno
Route::delete('/departamentos/{id}', [DepartamentoController::class, 'destroy']); //Eliminar un alumno
Route::post('/departamentos/{id}/asignar-alumno', [DepartamentoController::class, 'asignarDepartamento']); //Asignar departamento a un alumno

//api para areas
Route::apiResource('areas', AreaController::class);
Route::get('departamentos/{departamento}/areas', [AreaController::class, 'porDepartamento']);
Route::post('alumnos/{alumnoId}/asignar-area', [AreaController::class, 'asignarAreaAAlumno']);

// GET /api/areas - Listar todas las áreas

// POST /api/areas - Crear una nueva área

// GET /api/areas/{id} - Mostrar un área específica

// PUT/PATCH /api/areas/{id} - Actualizar un área

// DELETE /api/areas/{id} - Eliminar un área

// GET /api/departamentos/{departamentoId}/areas - Obtener áreas por departamento (nuevo endpoint)


//Api para horas trabajadas
Route::apiResource('horas-trabajadas', HoraTrabajadaController::class);
Route::get('alumnos/{alumno}/horas-trabajadas', [HoraTrabajadaController::class, 'porAlumno']);
Route::get('alumnos/{alumno}/total-horas', [HoraTrabajadaController::class, 'totalPorAlumno']);
Route::post('horas-trabajadas/por-rango', [HoraTrabajadaController::class, 'porRangoFechas']);
Route::post('alumnos/{alumno}/asignar-plan', [HoraTrabajadaController::class, 'asignarPlanTrabajo']);
Route::post('alumnos/{alumno}/horas-trabajadas', [HoraTrabajadaController::class, 'store']);

// Rutas para planes de trabajo
Route::apiResource('planes-trabajo', PlanTrabajoController::class);
Route::post('planes-trabajo/{id}/asignar-alumno', [PlanTrabajoController::class, 'asignarAlumno']);
Route::get('alumnos/{alumno}/planes', [PlanTrabajoController::class, 'planesPorAlumno']);
Route::put('planes-trabajo/{planId}/actualizar-fechas/{alumnoId}', [PlanTrabajoController::class, 'actualizarFechas']);

// GET /api/horas-trabajadas - Listar todos los registros

// POST /api/horas-trabajadas - Crear nuevo registro

// GET /api/horas-trabajadas/{id} - Mostrar registro específico

// PUT/PATCH /api/horas-trabajadas/{id} - Actualizar registro

// DELETE /api/horas-trabajadas/{id} - Eliminar registro

// GET /api/alumnos/{alumnoId}/horas-trabajadas - Horas por alumno

// GET /api/alumnos/{alumnoId}/total-horas - Total de horas por alumno

// POST /api/horas-trabajadas/por-rango - Horas por rango de fechas


// Autenticación
Route::post('/login', [UserController::class, 'login']);

// Operaciones CRUD
Route::prefix('users')->group(function () {
    Route::get('/', [UserController::class, 'index']);         // Listar usuarios
    Route::post('/', [UserController::class, 'store']);        // Crear usuario
    Route::get('/{id}', [UserController::class, 'show']);      // Ver usuario
    Route::put('/{id}', [UserController::class, 'update']);    // Actualizar usuario
    Route::delete('/{id}', [UserController::class, 'destroy']); // Eliminar usuario
});

Route::apiResource('planes', PlanTrabajoController::class)->only(['index', 'store', 'show']);

// Rutas para alumnos
Route::delete('/alumnos/{alumnoId}/planes/{planId}', [AlumnoController::class, 'eliminarPlanTrabajo']);

// Route::middleware('auth:sanctum')->group(function () {
//     // Rutas de alumnos
//     Route::get('/alumnos', [AlumnoController::class, 'index']);
//     Route::post('/alumnos', [AlumnoController::class, 'store']);
//     Route::get('/alumnos/{id}', [AlumnoController::class, 'show']);
//     Route::put('/alumnos/{id}', [AlumnoController::class, 'update']);
//     Route::delete('/alumnos/{id}', [AlumnoController::class, 'destroy']);
//     Route::get('/alumnos/{id}/planes', [AlumnoController::class, 'planesTrabajoConDepartamento']);
//     Route::get('/alumnos/{id}/horas-por-mes', [AlumnoController::class, 'horasPorMes']);
//     Route::post('/alumnos/{id}/horas-trabajadas', [AlumnoController::class, 'registrarHoras']);
//     Route::delete('/alumnos/{alumnoId}/planes/{planId}', [AlumnoController::class, 'eliminarPlanTrabajo']);
// });