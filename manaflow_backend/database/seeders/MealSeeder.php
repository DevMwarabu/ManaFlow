<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\MealDay;
use App\Models\Meal;

class MealSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $plan = [
            // Week 1
            1 => [
                'label' => 'Week 1 - Day 1 (Mon)',
                'breakfast' => ['Porridge + Tea + Avocado', ['porridge','tea','avocado']],
                'lunch' => ['Ugali + Sukuma + Beans', ['ugali','sukuma','beans']],
                'dinner' => ['Rice + Fish + Cabbage', ['rice','fish','cabbage']],
            ],
            2 => [
                'label' => 'Week 1 - Day 2 (Tue)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Githeri + Cabbage', ['githeri','cabbage']],
                'dinner' => ['Ugali + Omena + Sukuma', ['ugali','omena','sukuma']],
            ],
            3 => [
                'label' => 'Week 1 - Day 3 (Wed)',
                'breakfast' => ['Coffee + Butternut Porridge', ['coffee','butternut porridge']],
                'lunch' => ['Rice + Chicken Stew + Sukuma', ['rice','chicken','sukuma']],
                'dinner' => ['Chapati + Beans', ['chapati','beans']],
            ],
            4 => [
                'label' => 'Week 1 - Day 4 (Thu)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Ugali + Pork Stew + Cabbage', ['ugali','pork','cabbage']],
                'dinner' => ['Rice + Fish', ['rice','fish']],
            ],
            5 => [
                'label' => 'Week 1 - Day 5 (Fri)',
                'breakfast' => ['Butternut Porridge + Tea', ['butternut porridge','tea']],
                'lunch' => ['Githeri + Avocado', ['githeri','avocado']],
                'dinner' => ['Ugali + Meat Stew + Sukuma', ['ugali','beef','sukuma']],
            ],
            6 => [
                'label' => 'Week 1 - Day 6 (Sat)',
                'breakfast' => ['Tea + Chapati + Avocado', ['tea','chapati','avocado']],
                'lunch' => ['Rice + Chicken + Cabbage', ['rice','chicken','cabbage']],
                'dinner' => ['Ugali + Fish', ['ugali','fish']],
            ],
            7 => [
                'label' => 'Week 1 - Day 7 (Sun)',
                'breakfast' => ['Coffee + Porridge', ['coffee','porridge']],
                'lunch' => ['Pilau Rice + Meat + Kachumbari', ['pilau rice','beef','kachumbari']],
                'dinner' => ['Chapati + Beans', ['chapati','beans']],
            ],
            // Week 2
            8 => [
                'label' => 'Week 2 - Day 8 (Mon)',
                'breakfast' => ['Tea + Avocado + Porridge', ['tea','avocado','porridge']],
                'lunch' => ['Ugali + Sukuma + Beans', ['ugali','sukuma','beans']],
                'dinner' => ['Rice + Fish', ['rice','fish']],
            ],
            9 => [
                'label' => 'Week 2 - Day 9 (Tue)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Githeri + Cabbage', ['githeri','cabbage']],
                'dinner' => ['Ugali + Omena', ['ugali','omena']],
            ],
            10 => [
                'label' => 'Week 2 - Day 10 (Wed)',
                'breakfast' => ['Coffee + Porridge', ['coffee','porridge']],
                'lunch' => ['Rice + Chicken + Sukuma', ['rice','chicken','sukuma']],
                'dinner' => ['Chapati + Beans', ['chapati','beans']],
            ],
            11 => [
                'label' => 'Week 2 - Day 11 (Thu)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Ugali + Pork Stew + Sukuma', ['ugali','pork','sukuma']],
                'dinner' => ['Rice + Cabbage + Fish', ['rice','cabbage','fish']],
            ],
            12 => [
                'label' => 'Week 2 - Day 12 (Fri)',
                'breakfast' => ['Porridge + Tea', ['porridge','tea']],
                'lunch' => ['Githeri + Avocado', ['githeri','avocado']],
                'dinner' => ['Ugali + Meat Stew', ['ugali','beef']],
            ],
            13 => [
                'label' => 'Week 2 - Day 13 (Sat)',
                'breakfast' => ['Tea + Chapati + Avocado', ['tea','chapati','avocado']],
                'lunch' => ['Rice + Chicken Stew + Cabbage', ['rice','chicken','cabbage']],
                'dinner' => ['Ugali + Omena', ['ugali','omena']],
            ],
            14 => [
                'label' => 'Week 2 - Day 14 (Sun)',
                'breakfast' => ['Coffee + Porridge', ['coffee','porridge']],
                'lunch' => ['Pilau Rice + Pork + Kachumbari', ['pilau rice','pork','kachumbari']],
                'dinner' => ['Chapati + Sukuma', ['chapati','sukuma']],
            ],
            // Week 3
            15 => [
                'label' => 'Week 3 - Day 15 (Mon)',
                'breakfast' => ['Tea + Porridge + Avocado', ['tea','porridge','avocado']],
                'lunch' => ['Ugali + Beans + Sukuma', ['ugali','beans','sukuma']],
                'dinner' => ['Rice + Fish', ['rice','fish']],
            ],
            16 => [
                'label' => 'Week 3 - Day 16 (Tue) – Detox Day',
                'breakfast' => ['Seamoss Smoothie + Fruit', ['seamoss','cayenne','fruit']],
                'lunch' => ['Githeri + Sukuma', ['githeri','sukuma']],
                'dinner' => ['Ugali + Omena', ['ugali','omena']],
            ],
            17 => [
                'label' => 'Week 3 - Day 17 (Wed)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Rice + Chicken Stew', ['rice','chicken']],
                'dinner' => ['Chapati + Beans', ['chapati','beans']],
            ],
            18 => [
                'label' => 'Week 3 - Day 18 (Thu)',
                'breakfast' => ['Coffee + Porridge', ['coffee','porridge']],
                'lunch' => ['Ugali + Pork Stew + Cabbage', ['ugali','pork','cabbage']],
                'dinner' => ['Rice + Fish', ['rice','fish']],
            ],
            19 => [
                'label' => 'Week 3 - Day 19 (Fri)',
                'breakfast' => ['Tea + Porridge', ['tea','porridge']],
                'lunch' => ['Githeri + Avocado', ['githeri','avocado']],
                'dinner' => ['Ugali + Meat Stew', ['ugali','beef']],
            ],
            20 => [
                'label' => 'Week 3 - Day 20 (Sat)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Rice + Chicken + Sukuma', ['rice','chicken','sukuma']],
                'dinner' => ['Ugali + Fish', ['ugali','fish']],
            ],
            21 => [
                'label' => 'Week 3 - Day 21 (Sun)',
                'breakfast' => ['Coffee + Porridge', ['coffee','porridge']],
                'lunch' => ['Pilau Rice + Meat + Kachumbari', ['pilau rice','beef','kachumbari']],
                'dinner' => ['Chapati + Beans', ['chapati','beans']],
            ],
            // Week 4
            22 => [
                'label' => 'Week 4 - Day 22 (Mon)',
                'breakfast' => ['Porridge + Tea', ['porridge','tea']],
                'lunch' => ['Ugali + Sukuma + Beans', ['ugali','sukuma','beans']],
                'dinner' => ['Rice + Fish', ['rice','fish']],
            ],
            23 => [
                'label' => 'Week 4 - Day 23 (Tue)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Githeri + Cabbage', ['githeri','cabbage']],
                'dinner' => ['Ugali + Omena', ['ugali','omena']],
            ],
            24 => [
                'label' => 'Week 4 - Day 24 (Wed) – Detox Day',
                'breakfast' => ['Seamoss Water + Cayenne + Fruit', ['seamoss','cayenne','fruit']],
                'lunch' => ['Rice + Chicken Stew', ['rice','chicken']],
                'dinner' => ['Chapati + Sukuma', ['chapati','sukuma']],
            ],
            25 => [
                'label' => 'Week 4 - Day 25 (Thu)',
                'breakfast' => ['Tea + Chapati', ['tea','chapati']],
                'lunch' => ['Ugali + Pork Stew', ['ugali','pork']],
                'dinner' => ['Rice + Cabbage + Fish', ['rice','cabbage','fish']],
            ],
            26 => [
                'label' => 'Week 4 - Day 26 (Fri)',
                'breakfast' => ['Porridge + Tea', ['porridge','tea']],
                'lunch' => ['Githeri + Avocado', ['githeri','avocado']],
                'dinner' => ['Ugali + Meat Stew', ['ugali','beef']],
            ],
            27 => [
                'label' => 'Week 4 - Day 27 (Sat)',
                'breakfast' => ['Tea + Chapati + Avocado', ['tea','chapati','avocado']],
                'lunch' => ['Rice + Chicken + Cabbage', ['rice','chicken','cabbage']],
                'dinner' => ['Ugali + Omena', ['ugali','omena']],
            ],
            28 => [
                'label' => 'Week 4 - Day 28 (Sun)',
                'breakfast' => ['Coffee + Porridge', ['coffee','porridge']],
                'lunch' => ['Pilau Rice + Pork + Kachumbari', ['pilau rice','pork','kachumbari']],
                'dinner' => ['Chapati + Beans', ['chapati','beans']],
            ],
            // Week 5
            29 => [
                'label' => 'Week 5 - Day 29 (Mon)',
                'breakfast' => ['Tea + Porridge + Avocado', ['tea','porridge','avocado']],
                'lunch' => ['Ugali + Sukuma + Beans', ['ugali','sukuma','beans']],
                'dinner' => ['Rice + Fish', ['rice','fish']],
            ],
            30 => [
                'label' => 'Week 5 - Day 30 (Tue) – Detox Day',
                'breakfast' => ['Seamoss Smoothie + Cayenne + Fruit', ['seamoss','cayenne','fruit']],
                'lunch' => ['Githeri + Cabbage', ['githeri','cabbage']],
                'dinner' => ['Ugali + Omena', ['ugali','omena']],
            ],
        ];

        foreach ($plan as $dayNum => $data) {
            $day = MealDay::create([
                'day_number' => $dayNum,
                'label' => $data['label'] ?? null,
            ]);

            foreach (['breakfast','lunch','dinner'] as $type) {
                if (!isset($data[$type])) continue;
                [$title, $ingredients] = $data[$type];
                $isDetox = false;
                if (in_array($dayNum, [16,24,30]) && $type === 'breakfast') {
                    $isDetox = true;
                }
                Meal::create([
                    'meal_day_id' => $day->id,
                    'type' => $type,
                    'title' => $title,
                    'ingredients' => $ingredients,
                    'steps' => $this->defaultStepsFor($title, $type, $isDetox),
                    'is_detox' => $isDetox,
                ]);
            }
        }
    }

    private function defaultStepsFor(string $title, string $type, bool $detox): string
    {
        if ($detox) {
            return 'Blend/rinse seamoss; add cayenne and fruit; hydrate and sip mindfully.';
        }
        return match ($type) {
            'breakfast' => 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).',
            'lunch' => 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.',
            'dinner' => 'Light evening meal; prioritize protein and greens.',
            default => 'Prepare and enjoy mindfully.'
        };
    }
}
