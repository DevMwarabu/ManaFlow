<?php

use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

Route::get('/health', fn() => response()->json(['ok' => true]));

/**
 * GET /api/days
 * Returns an array of { day_number, label?, meals: [{ title, is_detox, ingredients:[], steps }] }
 */
Route::get('/days', function () {
    $days = DB::table('meal_days')
        ->orderBy('day_number')
        ->get(['id', 'day_number', 'label']);

    $meals = DB::table('meals')
        ->orderBy('id')
        ->get(['id', 'meal_day_id', 'type', 'title', 'ingredients', 'steps', 'is_detox']);

    $byDayId = [];
    foreach ($days as $d) {
        $byDayId[$d->id] = [
            'day_number' => (int)$d->day_number,
            'label'      => $d->label,
            'meals'      => [],
        ];
    }

    foreach ($meals as $m) {
        if (!isset($byDayId[$m->meal_day_id])) continue;
        $ingredients = [];
        if ($m->ingredients) {
            $decoded = json_decode($m->ingredients, true);
            if (is_array($decoded)) {
                $ingredients = $decoded;
            } else {
                // Fallback: split on comma if not valid JSON
                $ingredients = array_values(array_filter(array_map('trim', explode(',', $m->ingredients))));
            }
        }
        $byDayId[$m->meal_day_id]['meals'][] = [
            'title'       => $m->title,
            'is_detox'    => (bool)$m->is_detox,
            'ingredients' => $ingredients,
            'steps'       => $m->steps ?? '',
            'type'        => $m->type,
        ];
    }

    return array_values($byDayId);
});

/**
 * GET /api/today?date=YYYY-MM-DD&tz_offset_minutes=<int>&type=<breakfast|lunch|dinner>
 * - Selects meal type by local hour unless 'type' override is provided.
 */
Route::get('/today', function () {
    $dateStr     = request('date'); // 'YYYY-MM-DD'
    $tzOffsetMin = intval(request('tz_offset_minutes', 0));
    $forceType   = strtolower((string) request('type', ''));

    // Build client-local Carbon
    $tzOffsetStr = $tzOffsetMin >= 0
        ? sprintf('+%02d:%02d', intdiv($tzOffsetMin, 60), abs($tzOffsetMin) % 60)
        : sprintf('-%02d:%02d', intdiv(-$tzOffsetMin, 60), (-$tzOffsetMin) % 60);

    $nowUtc   = Carbon::now('UTC');
    $localNow = (clone $nowUtc)->setTimezone($tzOffsetStr);

    // If date provided, use it (local day), else use localNow's date
    $localDate = $dateStr
        ? Carbon::parse($dateStr . ' 00:00:00', $tzOffsetStr)
        : (clone $localNow)->startOfDay();

    // Type selection by local hour (unless overridden)
    $hour = $localNow->hour;
    $want = $forceType ?: ($hour < 11 ? 'breakfast' : ($hour < 16 ? 'lunch' : 'dinner'));

    // Map to day_number (adjust if you have a custom mapping)
    $dayNumber = intval($localDate->day);

    $day = DB::table('meal_days')->where('day_number', $dayNumber)->first(['id', 'day_number', 'label']);
    if (!$day) return response()->json(['message' => 'No day found'], 404);

    $meal = DB::table('meals')
        ->where('meal_day_id', $day->id)
        ->where('type', $want)
        ->orderBy('id')
        ->first(['type', 'title', 'ingredients', 'steps', 'is_detox']);

    if (!$meal) {
        // Fallback to any meal for the day
        $meal = DB::table('meals')
            ->where('meal_day_id', $day->id)
            ->orderBy('id')
            ->first(['type', 'title', 'ingredients', 'steps', 'is_detox']);
        if (!$meal) return response()->json(['message' => 'No meal for this day'], 404);
    }

    $ingredients = [];
    if ($meal->ingredients) {
        $decoded = json_decode($meal->ingredients, true);
        if (is_array($decoded)) {
            $ingredients = $decoded;
        } else {
            $ingredients = array_values(array_filter(array_map('trim', explode(',', $meal->ingredients))));
        }
    }

    return [
        'day_number' => (int)$day->day_number,
        'type'       => $meal->type,
        'label'      => $day->label ?? '',
        'meal'       => [
            'title'       => $meal->title,
            'is_detox'    => (bool)$meal->is_detox,
            'ingredients' => $ingredients,
            'steps'       => $meal->steps ?? '',
        ],
        'server_resolved' => [
            'local_time'         => $localNow->toDateTimeString(),
            'chosen_type'        => $want,
            'resolved_day_number'=> (int)$day->day_number,
            'tz_offset_minutes'  => $tzOffsetMin,
            'date_param'         => $dateStr,
        ],
    ];
});

/**
 * POST /api/meals/import-one
 * Upsert a single meal for a specific calendar date and type.
 * Body: { date: 'YYYY-MM-DD', type: 'breakfast'|'lunch'|'dinner', title, is_detox, ingredients: string[]|string, steps }
 */
Route::post('/meals/import-one', function () {
    // Simple Bearer token auth using .env API_TOKEN
    $auth = request()->header('Authorization', '');
    if (!preg_match('/^Bearer\s+(.+)$/i', $auth, $m) || $m[1] !== env('API_TOKEN')) {
        return response()->json(['message' => 'Unauthorized'], 401);
    }
    $dateStr  = request('date');
    $type     = strtolower((string) request('type', ''));
    $title    = (string) request('title', '');
    $isDetox  = (bool) request('is_detox', false);
    $steps    = (string) request('steps', '');
    $ingsIn   = request('ingredients', []);

    // Basic validation
    if (!$dateStr || !in_array($type, ['breakfast','lunch','dinner'], true) || $title === '') {
        return response()->json(['message' => 'Validation failed'], 422);
    }

    // Normalize ingredients to array of strings
    if (is_string($ingsIn)) {
        $ings = array_values(array_filter(array_map('trim', preg_split('/[\n,]+/', $ingsIn))));
    } elseif (is_array($ingsIn)) {
        $ings = array_values(array_filter(array_map(function($e){ return is_string($e) ? trim($e) : (is_numeric($e) ? (string)$e : ''); }, $ingsIn), function($e){ return $e !== ''; }));
    } else {
        $ings = [];
    }

    // Map calendar date to day_number (using calendar day-of-month as in current /today route)
    try {
        $date = Carbon::parse($dateStr);
    } catch (\Throwable $e) {
        return response()->json(['message' => 'Invalid date'], 422);
    }
    $dayNumber = (int) $date->day;

    $day = DB::table('meal_days')->where('day_number', $dayNumber)->first(['id']);
    if (!$day) return response()->json(['message' => 'Meal day not found'], 404);

    // Upsert by (meal_day_id, type)
    $payload = [
        'title'       => $title,
        'ingredients' => json_encode($ings),
        'steps'       => $steps,
        'is_detox'    => $isDetox ? 1 : 0,
        'updated_at'  => now(),
    ];

    $existing = DB::table('meals')
        ->where('meal_day_id', $day->id)
        ->where('type', $type)
        ->first(['id']);

    if ($existing) {
        DB::table('meals')->where('id', $existing->id)->update($payload);
    } else {
        $payload = array_merge($payload, [
            'meal_day_id' => $day->id,
            'type'        => $type,
            'created_at'  => now(),
        ]);
        DB::table('meals')->insert($payload);
    }

    // Return the stored row
    $row = DB::table('meals')
        ->where('meal_day_id', $day->id)
        ->where('type', $type)
        ->first(['meal_day_id','type','title','ingredients','steps','is_detox']);

    $ingredients = [];
    if ($row && $row->ingredients) {
        $decoded = json_decode($row->ingredients, true);
        if (is_array($decoded)) $ingredients = $decoded; else $ingredients = array_values(array_filter(array_map('trim', explode(',', $row->ingredients))));
    }

    return response()->json([
        'message' => 'ok',
        'meal' => [
            'type'       => $row->type,
            'title'      => $row->title,
            'is_detox'   => (bool)$row->is_detox,
            'ingredients'=> $ingredients,
            'steps'      => $row->steps ?? '',
        ],
    ]);
});

/**
 * POST /api/meals/import
 * Bulk upsert
 * Body: { items: [ {date, type, title, is_detox, ingredients, steps}, ... ] }
 */
Route::post('/meals/import', function () {
    // Simple Bearer token auth using .env API_TOKEN
    $auth = request()->header('Authorization', '');
    if (!preg_match('/^Bearer\s+(.+)$/i', $auth, $m) || $m[1] !== env('API_TOKEN')) {
        return response()->json(['message' => 'Unauthorized'], 401);
    }
    $items = request('items', []);
    if (!is_array($items) || empty($items)) {
        return response()->json(['message' => 'No items provided'], 422);
    }
    $results = [];
    foreach ($items as $i => $item) {
        try {
            // Simulate a nested request by setting global request temporarily
            $date = $item['date'] ?? null;
            $type = $item['type'] ?? null;
            $title = $item['title'] ?? null;
            $isDetox = $item['is_detox'] ?? false;
            $ingredients = $item['ingredients'] ?? [];
            $steps = $item['steps'] ?? '';

            // Call the same logic inline without another HTTP hop
            $dateStr  = $date;
            $typeStr  = is_string($type) ? strtolower($type) : '';
            if (!$dateStr || !in_array($typeStr, ['breakfast','lunch','dinner'], true) || !is_string($title) || $title === '') {
                $results[] = ['index' => $i, 'status' => 422];
                continue;
            }
            if (is_string($ingredients)) {
                $ings = array_values(array_filter(array_map('trim', preg_split('/[\n,]+/', $ingredients))));
            } elseif (is_array($ingredients)) {
                $ings = array_values(array_filter(array_map(function($e){ return is_string($e) ? trim($e) : (is_numeric($e) ? (string)$e : ''); }, $ingredients), function($e){ return $e !== ''; }));
            } else { $ings = []; }

            try { $dateObj = Carbon::parse($dateStr); } catch (\Throwable $e) { $results[] = ['index' => $i, 'status' => 422]; continue; }
            $dayNumber = (int) $dateObj->day;
            $day = DB::table('meal_days')->where('day_number', $dayNumber)->first(['id']);
            if (!$day) { $results[] = ['index' => $i, 'status' => 404]; continue; }

            $payload = [
                'title'       => $title,
                'ingredients' => json_encode($ings),
                'steps'       => (string)$steps,
                'is_detox'    => $isDetox ? 1 : 0,
                'updated_at'  => now(),
            ];
            $existing = DB::table('meals')->where('meal_day_id', $day->id)->where('type', $typeStr)->first(['id']);
            if ($existing) {
                DB::table('meals')->where('id', $existing->id)->update($payload);
            } else {
                $payload = array_merge($payload, [ 'meal_day_id' => $day->id, 'type' => $typeStr, 'created_at' => now() ]);
                DB::table('meals')->insert($payload);
            }
            $results[] = ['index' => $i, 'status' => 200];
        } catch (\Throwable $e) {
            $results[] = ['index' => $i, 'status' => 500, 'error' => $e->getMessage()];
        }
    }
    return response()->json(['message' => 'ok', 'results' => $results]);
});

// (controller-based routes removed; using closures above)
