<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\TareaController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Aquí definimos todas las rutas de la API que usará JWT.
| Este archivo es cargado manualmente desde bootstrap/app.php.
|
*/

// Rutas públicas (sin token)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login',    [AuthController::class, 'login']);

// Rutas protegidas con JWT
Route::middleware('auth:api')->group(function () {

    // Usuario autenticado
    Route::get('/me',       [AuthController::class, 'me']);
    Route::post('/logout',  [AuthController::class, 'logout']);
    Route::post('/refresh', [AuthController::class, 'refresh']);

    // CRUD de Tareas
    Route::get('/tareas',          [TareaController::class, 'index']);
    Route::post('/tareas',         [TareaController::class, 'store']);
    Route::get('/tareas/{id}',     [TareaController::class, 'show']);
    Route::put('/tareas/{id}',     [TareaController::class, 'update']);
    Route::delete('/tareas/{id}',  [TareaController::class, 'destroy']);
});
