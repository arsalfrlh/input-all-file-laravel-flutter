<?php

use App\Http\Controllers\FileApiController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

Route::get('/file',[FileApiController::class,'index']);
Route::post('/file/tambah',[FileApiController::class,'create']);
Route::post('/file/tambah/list',[FileApiController::class,'createList']);