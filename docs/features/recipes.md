# Recipes

A recipe page shows the photos, times, ingredients, instructions, categories and tags. The screen stays on while a recipe is open.

<div class="screenshots" markdown>

![Recipe page on a phone](recipe/phone-1.webp){ loading=lazy }
![Recipe page on a tablet](recipe/tablet-1.webp){ loading=lazy }

</div>

- **Scale the recipe**: use the plus and minus buttons above the ingredients to change the serving size.
- **Save recipe**: add it to one of your [books](books.md).
- **Nutrition**: shown if the author added nutrition data. [Read the values](#nutrition).
- **Open recipe source**: opens the original website, if the author added one.
- **Rate**, **share** or **add to Bring!**: available if [enabled on your server](index.md#features-that-depend-on-the-server).
- **Tick off steps**: select a step's number to mark it as done. The marks aren't saved.
- **View photos**: select a photo to see it in full size.

<div class="screenshots" markdown>

![Recipe ingredients on a phone](recipe/phone-2.webp){ loading=lazy }
![Recipe ingredients on a tablet](recipe/tablet-2.webp){ loading=lazy }

</div>

<div class="screenshots" markdown>

![Recipe details on a phone](recipe/phone-3.webp){ loading=lazy }
![Recipe details on a tablet](recipe/tablet-3.webp){ loading=lazy }

</div>

## Nutrition

The table adds up all ingredients with nutrition data. Ingredients without data are missing from the total.

- The values are for the whole recipe in the serving size you've chosen, not for a single portion. For one portion, divide them by the number of servings above the ingredients.
- The percentages show the share of each nutrient by weight, not of a recommended daily amount.

!!! warning "The number above the values is wrong"

    In the current version, the table's header shows "1" for the original serving size, even if the recipe is for 4 portions. The values are still for all 4.

## Ratings

Select one to five stars to rate a recipe. Each account has one rating per recipe, which you can change or delete at any time. The page shows the average and how many people gave each number of stars. You can also rate your own recipes.

## Guided cooking

Select **Guided cooking** to go through the recipe one step at a time, with times and ingredients alongside. Tick off ingredients as you use them. You can change the font size in the options menu. Guided cooking isn't available if the screen or window is too small.

<div class="screenshots" markdown>

![Guided cooking on a phone](guided-cooking/phone.webp){ loading=lazy }
![Guided cooking on a tablet](guided-cooking/tablet.webp){ loading=lazy }

</div>

## Share a recipe

**Share** creates a link to the recipe. Anyone with the link can view the recipe and its pictures in a browser, without an account. Links stay valid for a long time, [1800 days by default](https://flavormate.github.io/flavormate-server/configuration/features/#share).

The web page also has a button to open the recipe in the app. That works if the app is connected to the same server.

## Edit, delete or transfer

The menu on the recipe page contains these actions:

| Action       | Who can use it |
|--------------|----------------|
| Edit         | Owner, administrators |
| Delete       | Owner, administrators |
| Change owner | Administrators |

Editing opens the recipe as a draft in the [recipe editor](recipe-editor.md).
