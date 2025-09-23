<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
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
     * POST /api/meals/import-one
     * Upsert a single meal for a specific calendar date and type.
     * Body: { date: 'YYYY-MM-DD', type: 'breakfast'|'lunch'|'dinner', title, is_detox, ingredients: string[], steps }
     */
    public function importOne(Request $request)
    {
        $v = Validator::make($request->all(), [
            'date' => ['required', 'date'],
            'type' => ['required', 'string', Rule::in(['breakfast', 'lunch', 'dinner'])],
            'title' => ['required', 'string', 'max:255'],
            'is_detox' => ['nullable', 'boolean'],
            'ingredients' => ['nullable'],
            'steps' => ['nullable', 'string'],
        ]);
        if ($v->fails()) {
            return response()->json(['message' => 'Validation failed', 'errors' => $v->errors()], 422);
        }

        $date = Carbon::parse($request->input('date'));
        $type = strtolower($request->input('type'));
        $title = $request->input('title');
        $isDetox = (bool) $request->input('is_detox', false);
        $steps = (string) $request->input('steps', '');
        $ingredients = $request->input('ingredients', []);
        if (is_string($ingredients)) {
            // Allow comma or newline separated string
            $ingredients = preg_split('/[\n,]+/', $ingredients);
        }
        if (!is_array($ingredients)) {
            $ingredients = [];
        }
        // Normalize to array of non-empty strings
        $ingredients = array_values(array_filter(array_map(function ($e) {
            if (is_string($e)) return trim($e);
            if (is_numeric($e)) return (string) $e;
            return '';
        }, $ingredients), function ($e) {
            return $e !== '';
        }));

        // Map calendar date to 30-day cycle day_number
        $dayNumber = (($date->day - 1) % 30) + 1;
        $mealDay = MealDay::where('day_number', $dayNumber)->first();
        if (!$mealDay) {
            return response()->json(['message' => 'Meal day not found for computed day_number'], 404);
        }

        $meal = Meal::updateOrCreate(
            [
                'meal_day_id' => $mealDay->id,
                'type' => $type,
            ],
            [
                'title' => $title,
                'ingredients' => $ingredients,
                'steps' => $steps,
                'is_detox' => $isDetox,
            ]
        );

        return response()->json(['message' => 'ok', 'meal' => $meal], 200);
    }

    /**
     * POST /api/meals/import
     * Bulk upsert: { items: [ {date, type, title, is_detox, ingredients, steps}, ... ] }
     */
    public function importBulk(Request $request)
    {
        $items = $request->input('items', []);
        if (!is_array($items) || empty($items)) {
            return response()->json(['message' => 'No items provided'], 422);
        }

        $results = [];
        foreach ($items as $i => $item) {
            try {
                $req = new Request($item);
                $resp = $this->importOne($req);
                $status = $resp->getStatusCode();
                $results[] = ['index' => $i, 'status' => $status];
            } catch (\Throwable $e) {
                $results[] = ['index' => $i, 'status' => 500, 'error' => $e->getMessage()];
            }
        }

        return response()->json(['message' => 'ok', 'results' => $results]);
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
