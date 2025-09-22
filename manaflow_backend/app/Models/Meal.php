<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\MealDay; // added this line to import MealDay model

class Meal extends Model
{
    protected $fillable = [
        'meal_day_id',
        'type',
        'title',
        'ingredients',
        'steps',
        'is_detox',
    ];

    protected $casts = [
        'ingredients' => 'array',
        'is_detox' => 'boolean',
    ];

    public function day()
    {
        return $this->belongsTo(MealDay::class, 'meal_day_id');
    }
}
