<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\MealDay;
use App\Models\Meal;
use Carbon\Carbon;

class MealController extends Controller
{
    /**
     * GET /api/today
     * Return today's meal for the current timeframe (breakfast/lunch/dinner)
     */
    public function today(Request $request)
    {
        $now = Carbon::now();
        $dayNumber = (($now->day - 1) % 30) + 1;
        $type = $this->currentMealType($now);

        $day = MealDay::with(['meals' => function ($q) use ($type) {
            $q->where('type', $type);
        }])->where('day_number', $dayNumber)->first();

        if (!$day) {
            return response()->json(['message' => 'No meal found for today'], 404);
        }

        return response()->json([
            'day_number' => $day->day_number,
            'label' => $day->label,
            'type' => $type,
            'meal' => $day->meals->first(),
        ]);
    }

    /**
     * GET /api/days
     * Return all days with their meals
     */
    public function days()
    {
        $days = MealDay::with('meals')->orderBy('day_number')->get();
        return response()->json($days);
    }

    /**
     * GET /api/days/{day}
     */
    public function day(int $day)
    {
        $dayModel = MealDay::with('meals')->where('day_number', $day)->first();
        if (!$dayModel) {
            return response()->json(['message' => 'Day not found'], 404);
        }
        return response()->json($dayModel);
    }

    /**
     * GET /api/week/{week}
     * week: 1..5 (week 5 holds days 29-30)
     */
    public function week(int $week)
    {
        if ($week < 1 || $week > 5) {
            return response()->json(['message' => 'Week out of range'], 422);
        }
        $start = ($week - 1) * 7 + 1;
        $end = min($start + 6, 30);
        $days = MealDay::with('meals')
            ->whereBetween('day_number', [$start, $end])
            ->orderBy('day_number')
            ->get();
        return response()->json([
            'week' => $week,
            'days' => $days,
        ]);
    }

    private function currentMealType(Carbon $now): string
    {
        $hour = (int) $now->format('H');
        if ($hour < 11) return 'breakfast';
        if ($hour < 16) return 'lunch';
        return 'dinner';
    }
}
