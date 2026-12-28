class ErrorMessageAuth {
  static const String nameNoInput = "Name is required.";
  static const String usernameNoInput = "Username is required.";
  static const String usernameAlreadyTaken = "This username is already taken.";
  static const String usernameContainSpace = "Username cannot contain spaces.";
  static const String usernameContainSymbol = "Username cannot contain symbols.";
  static const String genderNoSelect = "Gender must be selected.";
  static const String emailNoInput = "Email is required.";
  static const String emailContainSpace = "Email cannot contain spaces.";
  static const String emailInvalid = 'Invalid email format.';
  static const String emailAlreadyTaken = "This email already registered.";
  static const String passwordNoInput = "Password is required.";
  static const String passwordMin8Character = "Password must be at least 8 characters long.";
  static const String passwordMin1Symbol = "Password must contain at least 1 symbol.";
}

class ErrorMessageRecipe {
  static const String nameNoInput = "Name recipe is required.";
  static const String descriptionNoInput = "Description recipe is required.";
  static const String categoryNoSelect = "Category recipe must be selected.";
  static const String cookingTimeNoInput = "Cooking time is required.";
  static const String cookingTimeCanNotZero = "Cooking time must be greater than zero.";
  static const String ingredientsNoInput = "Ingredients recipe is required.";
  static const String ingredientsInvalid = "Ingredients and quantities must be valid input.";
  static const String instrcuctionNoInput = "Instruction recipe is required.";
  static const String imageNoInput = 'Recipe image is required.';
}