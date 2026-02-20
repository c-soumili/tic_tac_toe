/// Unified error enum for all Firebase and internal errors.
enum AppError {
  // Firebase errors
  unknown,
  dataNotFound,
  unexpectedError,
  unableToFetchData,
  tooManyRequests,
  networkError,
  firebaseAuthError,

  // Internal errors
  noDataAvailable,
  userNotCreated,
  userNotSaved;

  String getErrorMessage() {
    switch (this) {
      case dataNotFound:
        return "Could not find data.";
      case unexpectedError:
        return "An unexpected error occurred. Please try again.";
      case unableToFetchData:
        return "Unable to fetch data.";
      case tooManyRequests:
        return "Too many requests. Please try again after sometime.";
      case networkError:
        return "No internet connection found !";
      case firebaseAuthError:
        return "Error occurred while authenticating user.";
      case noDataAvailable:
        return "No data found.";
      case userNotCreated:
        return "Could not create user, please try again";
      case userNotSaved:
        return "Could not save user in local. All your data will be lost after closing application.";
      default:
        return "Unknown error has occurred.";
    }
  }
}

class PreferenceException implements Exception {}
