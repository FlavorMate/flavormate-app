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

- **Amount**: decimals work with a point or a comma, such as `1.5` or `1,5`. Leave out separators for thousands, because `1,000` counts as 1.
- **Unit**: type a few letters and choose from the suggestions, or type the complete name. Abbreviations such as "g" work too. You can't add your own units.
- **Order**: drag the handle on the right of a group or entry.

### Tags and categories

Categories are fixed. Choose as many as you like. Tags are your own keywords. They are saved in lowercase, with hyphens instead of spaces and without special characters.

### Photos

Add photos one at a time from your photo library. Drag the handle on the right of a photo to change the order in which the recipe shows them. Select a photo to see it in full size.

Open the menu of a photo to:

- **Use it as cover**: lists and shared links show the cover. If you don't choose one, the newest photo is used. **Reset cover** undoes your choice.
- **Move it** one place forward or back, if you'd rather not drag.
- **Delete it**: if it was the cover, the newest photo is used again.

## Drafts

Drafts are stored on the server, so you can start on one device and continue on another. They save automatically about a second after your last change, or when you leave the page. If saving fails, the app shows a message. What you typed is sent again with your next change. Change the field again to retry.

The icon at the top right of the draft's overview shows whether your last changes are saved.

The list of drafts shows a state for each one:

- **New**: becomes a new recipe when you upload it.
- **Update**: changes an existing recipe. The published recipe stays the same until you upload the draft.

Uploading a draft removes it from the list. If you delete a draft, an existing recipe isn't affected.

If someone else published changes to the recipe after you created your draft, the app asks what to do:

- **Publish anyway** replaces the whole recipe with your version. Their changes are lost.
- **Delete draft** keeps their version. Your changes are lost.
- **Cancel** keeps your draft, so you can compare it with the published recipe first.

## Scale amounts in instructions

Ingredient amounts change with the serving size, but numbers in the instructions don't. To scale a number there too, put it in double square brackets:

```text
Add [[250]] ml of milk and stir for 5 minutes.
```

If someone doubles the serving, they read "Add 500 ml of milk and stir for 5 minutes."

Only put a number between the brackets, without the unit. Decimals work with a point or a comma, such as `[[1.5]]`. If it isn't a number, the text stays as it is, including the brackets.

## Add nutrition

Open an ingredient and select **Add nutrition**. Then either:

- enter the values yourself under **Custom**, or
- enter or scan the product's barcode (EAN) under **OpenFoodFacts**, if your server has it enabled.

Open Food Facts only works if the amount is greater than 0 and the unit can be converted to grams:

- **Weight**: milligram, gram, kilogram, ounce, pound
- **Volume**: milliliter, centiliter, deciliter, liter, teaspoon, tablespoon, cup, pint, quart, gallon. The app counts 1 ml as 1 g, so the values are less exact for ingredients that are lighter or heavier than water, such as flour or honey.

The server looks up new products once an hour, so the values can take a while to appear. To enter values yourself again, delete the EAN first.

To start from an existing recipe instead, see [Import and export](import-and-export.md).
