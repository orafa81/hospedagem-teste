<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/teste', function () {
    return response()->json([
        'status' => 'success',
        'message' => 'Laravel funcionando!',
        'framework' => app()->version(),
        'php' => PHP_VERSION
    ]);
});