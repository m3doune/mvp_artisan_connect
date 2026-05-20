/// French string constants for ArtisanConnect.
class AppStrings {
  AppStrings._();

  // App
  static const appTitle = 'ArtisanConnect';

  // Sign-in
  static const signInTitle = 'Trouvez un artisan vérifié à Dakar';
  static const signInButton = 'Continuer avec Google';
  static const signInTagline = 'Le savoir-faire à portée de main.';
  static const signInFooterPrefix = 'Pas encore de compte ? ';
  static const signInFooterLink = "S'inscrire";

  // Onboarding
  static const onboardingTitle = 'Bienvenue';
  static const onboardingPhone = 'Numéro de téléphone';
  static const onboardingFirstName = 'Prénom';
  static const onboardingLastName = 'Nom';
  static const onboardingRole = 'Je suis...';
  static const roleCustomer = 'Un client';
  static const roleArtisan = 'Un artisan';
  static const onboardingContinue = 'Continuer';

  // Navigation
  static const navHome = 'Accueil';
  static const navActivity = 'Activité';
  static const navMessages = 'Messages';
  static const navProfile = 'Profil';

  // Empty states (generic)
  static const emptyStateTitle = 'Rien pour le moment';
  static const emptyStateSubtitle = 'Vos éléments apparaîtront ici';
  static const emptyStateAction = 'Commencer';

  // Profile / Devenir Artisan
  static const becomeArtisanTitle = 'Devenir Artisan';
  static const saveButton = 'Enregistrer';
  static const bioLabel = 'Bio';
  static const bioPlaceholder = 'Décrivez votre expérience...';
  static const bioCounter = '/200';
  static const yearsExperienceLabel = "Années d'expérience";
  static const categoriesLabel = 'Catégories';
  static const categoriesMaxHint = 'Maximum 3 catégories';
  static const zonesLabel = 'Zones';
  static const zonesMaxHint = 'Maximum 3 zones';
  static const selectZones = 'Sélectionner des zones';
  static const displacementFeeLabel = 'Frais de déplacement';
  static const fcfaSuffix = 'FCFA';
  static const paymentMethodsLabel = 'Moyens de paiement';
  static const paymentCash = 'Espèces (Cash)';
  static const paymentWave = 'Wave';
  static const paymentOrangeMoney = 'Orange Money';
  static const profilePhotoHint = 'Photo de profil';

  // Validation errors
  static const errorBioRequired = 'La bio est requise';
  static const errorBioTooLong = 'La bio ne doit pas dépasser 200 caractères';
  static const errorExperienceInvalid = "L'expérience doit être entre 0 et 50";
  static const errorCategoriesRequired = 'Sélectionnez au moins 1 catégorie';
  static const errorCategoriesMax = 'Maximum 3 catégories autorisées';
  static const errorZonesRequired = 'Sélectionnez au moins 1 zone';
  static const errorZonesMax = 'Maximum 3 zones autorisées';
  static const errorFeeInvalid = 'Le frais de déplacement doit être ≥ 0';
  static const errorPaymentRequired = 'Sélectionnez au moins un moyen de paiement';

  // Profile edit success/error
  static const profileSaved = 'Profil enregistré avec succès';
  static const profileSaveError = "Erreur lors de l'enregistrement";
}
