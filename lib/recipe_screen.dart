import 'package:flutter/material.dart';

import 'main.dart' show KitchlyColorsContext;

// RECIPE MODEL
class Recipe {
  final String name;
  final String description;
  final String cookingTime;
  final String cuisine;
  final String mealType;
  final List<String> ingredients;
  final List<String> instructions;

  const Recipe({
    required this.name,
    required this.description,
    required this.cookingTime,
    required this.cuisine,
    required this.mealType,
    required this.ingredients,
    required this.instructions,
  });
}

// RECIPE IMAGE PATHS
String getRecipeImagePath(Recipe recipe) {
  switch (recipe.name) {
    case 'Tortang Talong':
      return 'assets/images/tortang_talong.jpg';
    case 'Kimchi Fried Rice':
      return 'assets/images/kimchi_fried_rice.jpg';
    case 'Thai Vegetable Omelette':
      return 'assets/images/thai_vegetable_omelette.jpg';
    case 'Filipino Garlic Fried Rice':
      return 'assets/images/filipino_garlic_fried_rice.jpg';
    case 'Chicken Adobo':
      return 'assets/images/chicken_adobo.jpg';
    case 'Bibimbap':
      return 'assets/images/bibimbap.jpg';
    case 'Pad Thai':
      return 'assets/images/pad_thai.jpg';
    case 'Korean Beef Bulgogi Bowl':
      return 'assets/images/korean_beef_bulgogi_bowl.jpg';
    case 'Turon':
      return 'assets/images/turon.jpg';
    case 'Korean Vegetable Pancakes':
      return 'assets/images/korean_vegetable_pancakes.jpg';
    case 'Thai Banana Fritters':
      return 'assets/images/thai_banana_fritters.jpg';
    case 'Kwek-Kwek':
      return 'assets/images/kwek_kwek.jpg';
    case 'Sinigang na Baboy':
      return 'assets/images/sinigang_na_baboy.jpg';
    case 'Dakgalbi':
      return 'assets/images/dakgalbi.jpg';
    case 'Thai Basil Chicken':
      return 'assets/images/thai_basil_chicken.jpg';
    case 'Korean Soy Garlic Chicken':
      return 'assets/images/korean_soy_garlic_chicken.jpg';
    default:
      return '';
  }
}

// REUSABLE RECIPE IMAGE
class RecipeImage extends StatelessWidget {
  final Recipe recipe;
  final double height;
  final double width;

  const RecipeImage({
    super.key,
    required this.recipe,
    required this.height,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = getRecipeImagePath(recipe);
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: height,
      width: width,
      child: imagePath.isEmpty
          ? _fallbackImage(colors)
          : Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _fallbackImage(colors);
              },
            ),
    );
  }

  Widget _fallbackImage(ColorScheme colors) {
    return Container(
      height: height,
      width: width,
      color: colors.primary.withValues(alpha: 0.12),
      child: Icon(Icons.restaurant, size: 42, color: colors.primary),
    );
  }
}

// SAMPLE RECIPES
final List<Recipe> sampleRecipes = [
  // BREAKFAST
  Recipe(
    name: 'Tortang Talong',
    description:
        'A Filipino eggplant omelette made with roasted eggplant and eggs.',
    cookingTime: '20 mins',
    cuisine: 'Filipino',
    mealType: 'Breakfast',
    ingredients: ['Eggplant', 'Eggs', 'Onion', 'Salt', 'Cooking Oil'],
    instructions: [
      'Grill or roast the eggplant until the skin becomes soft.',
      'Peel the eggplant and flatten it using a fork.',
      'Beat the eggs with chopped onion and a little salt.',
      'Dip the eggplant into the egg mixture.',
      'Fry until both sides are golden brown.',
      'Serve with rice and your preferred dipping sauce.',
    ],
  ),
  Recipe(
    name: 'Kimchi Fried Rice',
    description: 'Korean fried rice with kimchi, garlic, and egg.',
    cookingTime: '15 mins',
    cuisine: 'Korean',
    mealType: 'Breakfast',
    ingredients: [
      'Rice',
      'Kimchi',
      'Eggs',
      'Garlic',
      'Soy Sauce',
      'Cooking Oil',
    ],
    instructions: [
      'Heat oil in a pan.',
      'Saute the garlic until fragrant.',
      'Add chopped kimchi and cook for a few minutes.',
      'Add the cooked rice and mix well.',
      'Season with soy sauce.',
      'Top with a fried egg and serve.',
    ],
  ),
  Recipe(
    name: 'Thai Vegetable Omelette',
    description: 'A fluffy Thai-style omelette with fresh vegetables.',
    cookingTime: '15 mins',
    cuisine: 'Thai',
    mealType: 'Breakfast',
    ingredients: [
      'Eggs',
      'Carrots',
      'Onion',
      'Tomatoes',
      'Fish Sauce',
      'Cooking Oil',
    ],
    instructions: [
      'Beat the eggs in a bowl.',
      'Add chopped carrots, onion, and tomatoes.',
      'Season with a little fish sauce.',
      'Heat oil in a pan.',
      'Pour in the egg mixture.',
      'Cook until fluffy and golden on both sides.',
      'Serve with steamed rice.',
    ],
  ),
  Recipe(
    name: 'Filipino Garlic Fried Rice',
    description: 'Sinangag, a Filipino breakfast favorite made with garlic and leftover rice.',
    cookingTime: '10 mins',
    cuisine: 'Filipino',
    mealType: 'Breakfast',
    ingredients: ['Rice', 'Garlic', 'Salt', 'Cooking Oil'],
    instructions: [
      'Break apart the leftover rice.',
      'Heat cooking oil in a pan.',
      'Saute minced garlic until golden brown.',
      'Add the rice and mix thoroughly.',
      'Season with salt.',
      'Continue cooking until heated through.',
      'Serve with eggs or your favorite breakfast dish.',
    ],
  ),

  // LUNCH
  Recipe(
    name: 'Chicken Adobo',
    description:
        'A classic Filipino dish of chicken simmered in soy sauce and vinegar.',
    cookingTime: '45 mins',
    cuisine: 'Filipino',
    mealType: 'Lunch',
    ingredients: [
      'Chicken',
      'Soy Sauce',
      'Vinegar',
      'Garlic',
      'Onion',
      'Bay Leaves',
      'Pepper',
    ],
    instructions: [
      'Combine chicken, soy sauce, vinegar, garlic, and pepper.',
      'Allow the chicken to marinate for at least 15 minutes.',
      'Transfer everything to a pot.',
      'Add bay leaves and onion.',
      'Simmer until the chicken is tender.',
      'Adjust the sauce according to your taste.',
      'Serve hot with steamed rice.',
    ],
  ),
  Recipe(
    name: 'Bibimbap',
    description:
        'A Korean rice bowl topped with vegetables, egg, and savory sauce.',
    cookingTime: '30 mins',
    cuisine: 'Korean',
    mealType: 'Lunch',
    ingredients: [
      'Rice',
      'Eggs',
      'Carrots',
      'Spinach',
      'Cucumber',
      'Ground Beef',
      'Soy Sauce',
    ],
    instructions: [
      'Cook the rice and set aside.',
      'Prepare the vegetables by slicing them into thin strips.',
      'Saute the carrots and spinach separately.',
      'Cook the ground beef with soy sauce.',
      'Fry an egg.',
      'Arrange the rice, vegetables, beef, and egg in a bowl.',
      'Serve with your preferred Korean sauce.',
    ],
  ),
  Recipe(
    name: 'Pad Thai',
    description: 'A popular Thai stir-fried noodle dish with vegetables and a tangy sauce.',
    cookingTime: '30 mins',
    cuisine: 'Thai',
    mealType: 'Lunch',
    ingredients: [
      'Rice Noodles',
      'Eggs',
      'Tofu',
      'Garlic',
      'Carrots',
      'Soy Sauce',
      'Peanuts',
    ],
    instructions: [
      'Soak the rice noodles according to package instructions.',
      'Heat oil in a pan and saute garlic.',
      'Add tofu and cook until lightly browned.',
      'Add the beaten eggs and scramble.',
      'Add the noodles and carrots.',
      'Season with soy sauce and mix thoroughly.',
      'Top with crushed peanuts before serving.',
    ],
  ),
  Recipe(
    name: 'Korean Beef Bulgogi Bowl',
    description:
        'Thinly sliced beef cooked in a sweet and savory Korean marinade.',
    cookingTime: '30 mins',
    cuisine: 'Korean',
    mealType: 'Lunch',
    ingredients: [
      'Beef',
      'Soy Sauce',
      'Garlic',
      'Onion',
      'Sugar',
      'Sesame Oil',
      'Rice',
    ],
    instructions: [
      'Slice the beef into thin pieces.',
      'Mix soy sauce, garlic, sugar, and sesame oil.',
      'Marinate the beef in the mixture.',
      'Heat a pan and cook the beef with sliced onion.',
      'Cook until the beef is tender and the sauce thickens.',
      'Serve over steamed rice.',
    ],
  ),

  // SNACKS
  Recipe(
    name: 'Turon',
    description: 'A Filipino snack made with banana and brown sugar wrapped in spring roll wrappers.',
    cookingTime: '20 mins',
    cuisine: 'Filipino',
    mealType: 'Snacks',
    ingredients: [
      'Banana',
      'Brown Sugar',
      'Spring Roll Wrapper',
      'Cooking Oil',
    ],
    instructions: [
      'Peel and slice the bananas lengthwise.',
      'Roll the banana pieces in brown sugar.',
      'Wrap each piece using a spring roll wrapper.',
      'Seal the wrapper with a little water.',
      'Heat oil in a pan.',
      'Fry until golden brown and crispy.',
      'Drain excess oil and serve.',
    ],
  ),
  Recipe(
    name: 'Korean Vegetable Pancakes',
    description: 'Crispy Korean-style pancakes filled with fresh vegetables.',
    cookingTime: '20 mins',
    cuisine: 'Korean',
    mealType: 'Snacks',
    ingredients: [
      'Flour',
      'Carrots',
      'Onion',
      'Spring Onion',
      'Eggs',
      'Water',
      'Cooking Oil',
    ],
    instructions: [
      'Combine flour, water, and egg in a bowl.',
      'Add sliced carrots, onion, and spring onion.',
      'Mix until the vegetables are coated.',
      'Heat oil in a frying pan.',
      'Spread the mixture evenly in the pan.',
      'Cook until crispy and golden on both sides.',
      'Slice and serve with dipping sauce.',
    ],
  ),
  Recipe(
    name: 'Thai Banana Fritters',
    description: 'Crispy fried banana slices coated in a light batter.',
    cookingTime: '20 mins',
    cuisine: 'Thai',
    mealType: 'Snacks',
    ingredients: [
      'Banana',
      'Flour',
      'Sugar',
      'Water',
      'Sesame Seeds',
      'Cooking Oil',
    ],
    instructions: [
      'Slice the bananas into thin pieces.',
      'Mix flour, sugar, and water to make a batter.',
      'Add sesame seeds to the batter.',
      'Dip the banana slices into the mixture.',
      'Heat oil in a pan.',
      'Fry until golden and crispy.',
      'Drain excess oil before serving.',
    ],
  ),
  Recipe(
    name: 'Kwek-Kwek',
    description: 'A popular Filipino street food made with boiled eggs coated in orange batter.',
    cookingTime: '25 mins',
    cuisine: 'Filipino',
    mealType: 'Snacks',
    ingredients: [
      'Quail Eggs',
      'Flour',
      'Cornstarch',
      'Annatto Powder',
      'Water',
      'Cooking Oil',
    ],
    instructions: [
      'Boil the quail eggs and remove their shells.',
      'Mix flour, cornstarch, annatto powder, and water.',
      'Stir until a smooth batter forms.',
      'Dip each egg into the batter.',
      'Heat oil in a pan.',
      'Deep-fry until the coating is crispy.',
      'Serve with vinegar or dipping sauce.',
    ],
  ),

  // DINNER
  Recipe(
    name: 'Sinigang na Baboy',
    description:
        'A Filipino sour pork soup with vegetables and tamarind flavor.',
    cookingTime: '60 mins',
    cuisine: 'Filipino',
    mealType: 'Dinner',
    ingredients: [
      'Pork',
      'Tomatoes',
      'Onion',
      'Radish',
      'Kangkong',
      'Sinigang Mix',
      'Water',
    ],
    instructions: [
      'Boil water in a large pot.',
      'Add the pork and simmer until tender.',
      'Add tomatoes and onion.',
      'Add the sinigang mix and stir.',
      'Add radish and cook until slightly tender.',
      'Add kangkong near the end of cooking.',
      'Season to taste and serve hot.',
    ],
  ),
  Recipe(
    name: 'Dakgalbi',
    description: 'A Korean spicy stir-fried chicken dish with vegetables.',
    cookingTime: '35 mins',
    cuisine: 'Korean',
    mealType: 'Dinner',
    ingredients: [
      'Chicken',
      'Cabbage',
      'Carrots',
      'Onion',
      'Garlic',
      'Soy Sauce',
      'Chili Paste',
    ],
    instructions: [
      'Cut the chicken into bite-sized pieces.',
      'Mix garlic, soy sauce, and chili paste.',
      'Coat the chicken with the sauce.',
      'Heat a pan and cook the chicken.',
      'Add cabbage, carrots, and onion.',
      'Stir-fry until the chicken is fully cooked and the vegetables are tender.',
      'Serve hot with rice.',
    ],
  ),
  Recipe(
    name: 'Thai Basil Chicken',
    description:
        'A Thai stir-fried chicken dish with garlic, chili, and fresh basil.',
    cookingTime: '25 mins',
    cuisine: 'Thai',
    mealType: 'Dinner',
    ingredients: [
      'Chicken',
      'Garlic',
      'Chili',
      'Basil',
      'Soy Sauce',
      'Fish Sauce',
      'Sugar',
    ],
    instructions: [
      'Mince the garlic and chili.',
      'Heat oil in a pan.',
      'Saute garlic and chili until fragrant.',
      'Add the chicken and cook thoroughly.',
      'Season with soy sauce, fish sauce, and sugar.',
      'Add fresh basil leaves.',
      'Stir until the basil wilts and serve with rice.',
    ],
  ),
  Recipe(
    name: 'Korean Soy Garlic Chicken',
    description: 'Tender chicken coated in a savory and slightly sweet Korean soy garlic sauce.',
    cookingTime: '30 mins',
    cuisine: 'Korean',
    mealType: 'Dinner',
    ingredients: [
      'Chicken',
      'Garlic',
      'Soy Sauce',
      'Sugar',
      'Flour',
      'Cooking Oil',
    ],
    instructions: [
      'Cut the chicken into bite-sized pieces.',
      'Season and lightly coat the chicken with flour.',
      'Heat oil in a pan and cook the chicken until golden and fully cooked.',
      'In another pan, combine soy sauce, garlic, and sugar.',
      'Simmer until the sauce thickens slightly.',
      'Add the cooked chicken and toss until coated.',
      'Serve with steamed rice.',
    ],
  ),
];

// RECIPE SUGGESTIONS SCREEN
class RecipeSuggestionsScreen extends StatefulWidget {
  final List<String> availableIngredients;

  const RecipeSuggestionsScreen({
    super.key,
    this.availableIngredients = const [],
  });

  @override
  State<RecipeSuggestionsScreen> createState() =>
      _RecipeSuggestionsScreenState();
}

class _RecipeSuggestionsScreenState extends State<RecipeSuggestionsScreen> {
  String selectedMeal = 'All';
  String selectedCuisine = 'All';

  final List<String> mealTypes = [
    'All',
    'Breakfast',
    'Lunch',
    'Snacks',
    'Dinner',
  ];

  final List<String> cuisines = ['All', 'Filipino', 'Korean', 'Thai'];

  List<Recipe> get filteredRecipes {
    return sampleRecipes.where((recipe) {
      final matchesMeal =
          selectedMeal == 'All' || recipe.mealType == selectedMeal;
      final matchesCuisine =
          selectedCuisine == 'All' || recipe.cuisine == selectedCuisine;
      return matchesMeal && matchesCuisine;
    }).toList();
  }

  int getAvailableCount(Recipe recipe) {
    final available = widget.availableIngredients
        .map((ingredient) => ingredient.trim().toLowerCase())
        .toSet();

    return recipe.ingredients.where((ingredient) {
      return available.contains(ingredient.toLowerCase());
    }).length;
  }

  List<String> getMissingIngredients(Recipe recipe) {
    final available = widget.availableIngredients
        .map((ingredient) => ingredient.trim().toLowerCase())
        .toSet();

    return recipe.ingredients.where((ingredient) {
      return !available.contains(ingredient.toLowerCase());
    }).toList();
  }

  String getAvailabilityLabel(Recipe recipe) {
    if (widget.availableIngredients.isEmpty) {
      return 'Add inventory to check';
    }

    final availableCount = getAvailableCount(recipe);
    final total = recipe.ingredients.length;

    if (availableCount == total) {
      return 'Ready to Cook';
    } else if (availableCount >= total / 2) {
      return 'Almost Ready';
    } else {
      return 'More Ingredients Needed';
    }
  }

  Color getAvailabilityColor(Recipe recipe, ColorScheme colors) {
    final kc = context.kitchly;

    if (widget.availableIngredients.isEmpty) {
      return colors.onSurfaceVariant;
    }

    final availableCount = getAvailableCount(recipe);
    final total = recipe.ingredients.length;

    if (availableCount == total) {
      return kc.fresh;
    } else if (availableCount >= total / 2) {
      return kc.warning;
    } else {
      return colors.onSurfaceVariant;
    }
  }

  IconData getMealIcon(String meal) {
    switch (meal) {
      case 'Breakfast':
        return Icons.wb_sunny_outlined;
      case 'Lunch':
        return Icons.lunch_dining_outlined;
      case 'Snacks':
        return Icons.cookie_outlined;
      case 'Dinner':
        return Icons.dinner_dining_outlined;
      default:
        return Icons.grid_view_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipes = filteredRecipes;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Recipe Suggestions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // MEAL CATEGORY SELECTOR
          SizedBox(
            height: 62,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: mealTypes.map((meal) {
                    final isSelected = selectedMeal == meal;

                    return GestureDetector(
                      onTap: () {
                        setState(() => selectedMeal = meal);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              getMealIcon(meal),
                              size: 17,
                              color: isSelected
                                  ? colors.onPrimary
                                  : colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              meal,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? colors.onPrimary
                                    : colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // CUISINE FILTER
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: cuisines.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cuisine = cuisines[index];
                final isSelected = selectedCuisine == cuisine;

                return ChoiceChip(
                  label: Text(cuisine),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => selectedCuisine = cuisine);
                  },
                  selectedColor: colors.primary.withValues(alpha: 0.16),
                  backgroundColor: colors.surface,
                  labelStyle: TextStyle(
                    color: isSelected ? colors.primary : colors.onSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  side: BorderSide(
                    color: isSelected ? colors.primary : theme.dividerColor,
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // RECIPE COUNT
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Text(
                  '${recipes.length} Recipes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  'Based on your selection',
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // RECIPE GRID
          Expanded(
            child: recipes.isEmpty
                ? Center(
                    child: Text(
                      'No recipes found.',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: recipes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 350,
                        ),
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];

                      return RecipeCard(
                        recipe: recipe,
                        availability: getAvailabilityLabel(recipe),
                        availabilityColor: getAvailabilityColor(recipe, colors),
                        availableCount: getAvailableCount(recipe),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailsScreen(
                                recipe: recipe,
                                availableIngredients:
                                    widget.availableIngredients,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// RECIPE CARD
class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final String availability;
  final Color availabilityColor;
  final int availableCount;
  final VoidCallback onTap;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.availability,
    required this.availabilityColor,
    required this.availableCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.45)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.12 : 0.04,
              ),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RecipeImage(recipe: recipe, height: 115),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.cuisine.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 10,
                        height: 1.3,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          recipe.cookingTime,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      availability,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: availabilityColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'View Recipe',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward,
                          size: 12,
                          color: colors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// RECIPE DETAILS SCREEN
class RecipeDetailsScreen extends StatelessWidget {
  final Recipe recipe;
  final List<String> availableIngredients;

  const RecipeDetailsScreen({
    super.key,
    required this.recipe,
    this.availableIngredients = const [],
  });

  List<String> get missingIngredients {
    final available = availableIngredients
        .map((ingredient) => ingredient.trim().toLowerCase())
        .toSet();

    return recipe.ingredients.where((ingredient) {
      return !available.contains(ingredient.toLowerCase());
    }).toList();
  }

  List<String> get matchedIngredients {
    final available = availableIngredients
        .map((ingredient) => ingredient.trim().toLowerCase())
        .toSet();

    return recipe.ingredients.where((ingredient) {
      return available.contains(ingredient.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasInventory = availableIngredients.isNotEmpty;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final kc = context.kitchly;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Recipe Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // RECIPE PHOTO
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: RecipeImage(recipe: recipe, height: 210),
            ),

            const SizedBox(height: 18),

            Text(
              recipe.cuisine.toUpperCase(),
              style: TextStyle(
                color: colors.primary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              recipe.name,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              recipe.description,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 16),

            // RECIPE INFORMATION
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    recipe.cookingTime,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.restaurant_menu, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    recipe.mealType,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // INGREDIENTS
            Text(
              'Ingredients',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 10),

            if (hasInventory) ...[
              Text(
                '${matchedIngredients.length} of ${recipe.ingredients.length} ingredients available in your inventory.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
              const SizedBox(height: 10),
            ],

            ...recipe.ingredients.map((ingredient) {
              final isAvailable = availableIngredients.any(
                (item) => item.trim().toLowerCase() == ingredient.toLowerCase(),
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasInventory
                          ? (isAvailable
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked)
                          : Icons.circle_outlined,
                      size: 17,
                      color: hasInventory && isAvailable
                          ? kc.fresh
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ingredient,
                        style: TextStyle(fontSize: 13, color: colors.onSurface),
                      ),
                    ),
                    if (hasInventory)
                      Text(
                        isAvailable ? 'Available' : 'Missing',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isAvailable ? kc.fresh : kc.warning,
                        ),
                      ),
                  ],
                ),
              );
            }),

            if (hasInventory && missingIngredients.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'You still need: ${missingIngredients.join(', ')}',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 25),

            // INSTRUCTIONS
            Text(
              'Cooking Instructions',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 12),

            ...List.generate(recipe.instructions.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 27,
                      height: 27,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        recipe.instructions[index],
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
