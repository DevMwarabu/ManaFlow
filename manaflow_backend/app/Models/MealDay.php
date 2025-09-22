<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\Meal; // added this line to import the Meal model

class MealDay extends Model
{
    protected $fillable = [
        'day_number',
        'label',
    ];

    public function meals()
    {
        return $this->hasMany(Meal::class);
    }
}
