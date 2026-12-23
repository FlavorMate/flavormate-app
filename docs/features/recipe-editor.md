# Recipe editor

Recipes are written as drafts. Other people only see a recipe once you upload it. Open **More** > **Recipe editor** to see your drafts and create new ones.

<div class="screenshots" markdown>

![Recipe editor on a phone](editor/phone.webp){ loading=lazy }
![Recipe editor on a tablet](editor/tablet.webp){ loading=lazy }

</div>

## Write a recipe

1. Create a draft.
2. Fill in the sections. The editor tells you if the draft still needs information.
3. Open the preview and check the recipe.
4. Upload it. The recipe is then on the server.

| Section               | Required | Contents |
|-----------------------|----------|----------|
| Common information    | Name only | Name and description |
| Serving               | Yes | Amount and unit, used for scaling |
| Durations             | At least one | Preparation, cook and rest time |
| Ingredient groups     | Yes | Ingredients with amount, unit and nutrition |
| Instruction groups    | Yes | The steps |
| Course                | Yes | Appetizer, main dish, dessert, side dish, bakery or drink |
| Dietary preference    | Yes | Meat, fish, vegetarian or vegan |
| Tags and categories   | No | Help others find the recipe |
| Media                 | No | Photos, less than 10 MB each |
| Recipe origin         | No | Web address of the original recipe |

The symbol next to each section shows how complete it is.

### Ingredients and instructions

Every group needs at least one entry, and every ingredient needs a name. Amounts and units are optional. Use groups to split a recipe into parts, for example dough and filling. A group without a name is shown as "Group 1", "Group 2" and so on in the editor.

- **Unit**: type a few letters and choose from the suggestions. Abbreviations such as "g" work too. You can't add your own units.
- **Order**: drag the handle on the right of a group or entry.

!!! warning "Check the order after moving something"

    In the current version, entries you move down end up one place too high, so moving down by one does nothing. Move the entry below it up instead. The order of instruction groups can't be changed at all. Trying to do so adds empty ingredient groups to the draft, which you then have to delete.

### Tags and categories

Categories are fixed. Choose as many as you like. Tags are your own keywords. They are saved in lowercase, with hyphens instead of spaces and without special characters.

### Photos

Add photos one at a time from your photo library. The newest photo becomes the cover, so add the one you want on top last. If you publish several new photos at once, the cover can also be a different one of them.

!!! note "New photos don't appear right away"

    In the current version, the media page may still show the old photos after you add or delete one. Leave the page and open it again.

## Drafts

Drafts are stored on the server, so you can start on one device and continue on another. They save automatically about a second after your last change. Wait a moment before leaving a page, or the last change may be lost.

The list of drafts shows a state for each one:

- **New**: becomes a new recipe when you upload it.
- **Update**: changes an existing recipe. The published recipe stays the same until you upload the draft.

Uploading a draft removes it from the list. If you delete a draft, an existing recipe isn't affected.

## Scale amounts in instructions

Ingredient amounts change with the serving size, but numbers in the instructions don't. To scale a number there too, put it in double square brackets:

```text
Add [[250]] ml of milk and stir for 5 minutes.
```

If someone doubles the serving, they read "Add 500 ml of milk and stir for 5 minutes."

Only put a number between the brackets, without the unit, and write decimals with a point: `[[1.5]]`.

!!! warning "Don't end a step with a scaled number"

    In the current version, the instructions can't be displayed if a step ends right after the brackets, as in `Add [[250]] g`. Write a few more words after the number, and check the preview before you upload.

## Add nutrition

Open an ingredient and select **Add nutrition**. Then either:

- enter the values yourself under **Custom**, or
- enter or scan the product's barcode (EAN) under **OpenFoodFacts**, if your server has it enabled.

Open Food Facts only works if the amount is greater than 0 and the unit can be converted to grams:

- **Weight**: milligram, gram, kilogram, ounce, pound
- **Volume**: milliliter, centiliter, deciliter, liter, teaspoon, tablespoon, cup, pint, quart, gallon

The server looks up new products once an hour, so the values can take a while to appear. To enter values yourself again, delete the EAN first.

!!! warning "Use grams with an EAN"

    In the current version, Open Food Facts values are only calculated correctly if the ingredient's unit is gram. With other units, the result is wrong: 2 kg counts as 2 g. Values you enter yourself aren't affected.

To start from an existing recipe instead, see [Import and export](import-and-export.md).
