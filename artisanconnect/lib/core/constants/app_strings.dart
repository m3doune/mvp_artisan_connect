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

  // Search & Discovery
  static const searchPlaceholder = 'Plombier, électricien...';
  static const categoriesTitle = 'Catégories';
  static const popularNearby = 'Populaires près de vous';
  static const seeAll = 'Voir tous →';
  static const results = 'Résultats';
  static const resultsCount = 'résultats';
  static const resultCount = '{N} résultats';
  static const emptyNoArtisansHeading = 'Aucun artisan trouvé';
  static const emptyNoArtisansBody =
      'Essayez de modifier vos filtres ou de chercher une autre catégorie.';
  static const emptyNoPopularHeading = "Pas encore d'artisans populaires";
  static const emptyNoPopularBody =
      'Les artisans vérifiés de votre zone apparaîtront ici.';
  static const networkError =
      'Impossible de charger les résultats. Vérifiez votre connexion et réessayez.';
  static const cachedUpdatedAgo = 'Mis à jour il y a {X} min';
  static const loadMore = 'Charger plus';
  static const gpsPermissionPrompt =
      'Autoriser l\'accès à votre position pour trouver des artisans près de chez vous.';
  static const selectMyZone = 'Sélectionner ma zone';
  static const filterRating = 'Note ⭐ 4.0+';
  static const filterPrice = 'Prix 💰';
  static const filterVerified = 'Vérifié 🔵';
  static const filterAvailable = 'Disponible 🟢';
  static const yearsExperience = '{N} ans d\'expérience';
  static const aboutSection = 'À propos';
  static const servicesSection = 'Services';
  static const serviceZoneSection = 'Zone de service';
  static const recentReviewsSection = 'Avis récents';
  static const ratingFormat = '★ {rating} ({count} avis)';
  static const servicePriceFormat = '{name} — {price} FCFA';
  static const displacementFeeFormat = 'Déplacement dès {fee} FCFA';
  static const artisanResponsePrefix = "Réponse de l'artisan:";
  static const quotePrice = 'Tarif sur devis';
  static const noDescription = 'Aucune description';
  static const seeAllReviews = 'Voir tous';
  static const bookingPlaceholder = 'Formulaire de réservation — Phase 4';
  static const statBookings = '{N} bookings';
  static const statAcceptance = '{N}% accepté';
  static const artisanDetailTitle = 'Artisan';

  // Home screen
  static const homeGreetingPrefix = 'Bonjour';

  // Zone names — matching migrations/002_seed_data.sql exactly
  static const zonePlateau = 'Plateau';
  static const zoneMedina = 'Médina';
  static const zoneFann = 'Fann';
  static const zonePointE = 'Point E';
  static const zoneAlmadies = 'Almadies';
  static const zoneNgor = 'Ngor';
  static const zoneOuakam = 'Ouakam';
  static const zoneSacreCoeur = 'Sacré-Cœur';
  static const zoneMermoz = 'Mermoz';
  static const zoneGrandDakar = 'Grand Dakar';
  static const zoneGrandYoff = 'Grand Yoff';
  static const zoneHlm = 'HLM';
  static const zoneParcellesAssainies = 'Parcelles Assainies';
  static const zoneGuediawaye = 'Guédiawaye';
  static const zonePatteDOie = "Patte d'Oie";
  static const zoneColobane = 'Colobane';
  static const zoneYoff = 'Yoff';
  static const zoneMaristes = 'Maristes';
  static const zoneGueuleTapee = 'Gueule Tapée';
  static const zoneFass = 'Fass';

  // Category display names
  static const categoryPlombier = 'Plombier';
  static const categoryElectricien = 'Électricien';
  static const categoryMacon = 'Maçon';
  static const categoryMenuisier = 'Menuisier';
  static const categoryPeintre = 'Peintre';
  static const categorySerrurier = 'Serrurier';
  static const categoryClimaticien = 'Climaticien';
  static const categoryJardinier = 'Jardinier';
  static const categoryMecanicien = 'Mécanicien';
  static const categoryTechnicienElectromenager = 'Technicien électroménager';
  static const categoryTapissier = 'Tapissier';
  static const categoryVitrier = 'Vitrier';
  static const categoryEtancheur = 'Étancheur';
}
