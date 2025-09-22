<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\MealController;

Route::get('/today', [MealController::class, 'today']);
Route::get('/days', [MealController::class, 'days']);
Route::get('/days/{day}', [MealController::class, 'day']);
Route::get('/week/{week}', [MealController::class, 'week']);
