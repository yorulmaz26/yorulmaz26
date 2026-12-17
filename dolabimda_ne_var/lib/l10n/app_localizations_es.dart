// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get accountDelete => 'Eliminar cuenta';

  @override
  String get accountDeleteBody =>
      'Tu cuenta y tus datos de identidad se eliminan para siempre. También puedes borrar los datos locales.';

  @override
  String get accountDeleteConfirm =>
      'Tu cuenta se eliminará para siempre. No se puede deshacer.';

  @override
  String get accountDeleted => 'Cuenta eliminada';

  @override
  String get accountDeletedLocalQuestion =>
      '¿Borrar también los datos locales de esta cuenta?';

  @override
  String get accountGuestBody =>
      'Usas la app como invitado. Con una cuenta puedes transferir tu armario; en esta versión los datos siguen en tu dispositivo.';

  @override
  String get accountReauthBody =>
      'Por seguridad, vuelve a escribir tu contraseña.';

  @override
  String get accountReauthTitle => 'Confirma que eres tú';

  @override
  String get accountResetPassword => 'Enviar enlace de restablecimiento';

  @override
  String get accountSignOut => 'Cerrar sesión';

  @override
  String get accountSignOutBody =>
      'Al cerrar sesión, tu armario sigue en este dispositivo vinculado a tu cuenta y vuelve al iniciar sesión. Pasas a modo invitado; otras cuentas no ven estos datos.';

  @override
  String get accountSignOutDeleteLocal =>
      'Borrar también los datos de esta cuenta en el dispositivo';

  @override
  String get accountSignedOut => 'Sesión cerrada.';

  @override
  String get accountVerified => 'Correo verificado';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Tu armario. Tu estilo. Tu mundo.';

  @override
  String get authEmail => 'Correo electrónico';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'Este correo usa otro método de inicio de sesión. Usa ese método.';

  @override
  String get authErrorCancelled => 'La acción se canceló.';

  @override
  String get authErrorEmailInUse =>
      'Ya existe una cuenta con este correo. Prueba a iniciar sesión.';

  @override
  String get authErrorGoogleFailed =>
      'No se pudo iniciar sesión con Google. Reintenta o usa el correo.';

  @override
  String get authErrorInvalidEmail => 'Introduce un correo válido.';

  @override
  String get authErrorNetwork =>
      'Sin conexión a Internet. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authErrorNotConfigured =>
      'El servicio de cuentas no está configurado en esta versión. Puedes usar la app como invitado.';

  @override
  String get authErrorNotVerified =>
      'Tu correo aún no está verificado. Revisa la bandeja (y el spam).';

  @override
  String get authErrorRequiresRecentLogin =>
      'Por seguridad, vuelve a iniciar sesión antes de esta acción.';

  @override
  String get authErrorTooManyRequests =>
      'Demasiados intentos. Inténtalo más tarde.';

  @override
  String get authErrorUnknown =>
      'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get authErrorUserDisabled => 'Esta cuenta ha sido desactivada.';

  @override
  String get authErrorUserNotFound =>
      'No se encontró una cuenta con este correo.';

  @override
  String get authErrorWeakPassword =>
      'La contraseña debe tener al menos 8 caracteres, una letra y un número.';

  @override
  String get authErrorWrongCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get authForgot => 'Olvidé mi contraseña';

  @override
  String get authGoogle => 'Continuar con Google';

  @override
  String get authHaveAccount => '¿Tienes cuenta? Inicia sesión';

  @override
  String get authHidePassword => 'Ocultar contraseña';

  @override
  String get authMigrateBody =>
      'Tienes ropa, conjuntos y planes guardados como invitado. ¿Transferirlos a esta cuenta? Las fotos idénticas no se duplicarán.';

  @override
  String authMigrateDone(Object count) {
    return 'Transferencia completa ($count prendas).';
  }

  @override
  String get authMigrateFailed =>
      'La transferencia falló; no se cambió ningún dato.';

  @override
  String get authMigrateKeep => 'Mantener separado';

  @override
  String get authMigrateTitle => '¿Transferir el armario de invitado?';

  @override
  String get authMigrateTransfer => 'Transferir';

  @override
  String get authName => 'Nombre';

  @override
  String get authNoAccount => '¿Sin cuenta? Regístrate';

  @override
  String get authOr => 'o';

  @override
  String get authPassword => 'Contraseña';

  @override
  String get authPasswordConfirm => 'Confirmar contraseña';

  @override
  String get authPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get authPasswordRule =>
      'Al menos 8 caracteres, con una letra y un número.';

  @override
  String get authResetBody =>
      'Escribe tu correo; si tienes cuenta, enviaremos un enlace.';

  @override
  String get authResetSend => 'Enviar enlace';

  @override
  String get authResetSent =>
      'Si existe una cuenta, se envió un enlace al correo.';

  @override
  String get authShowPassword => 'Mostrar contraseña';

  @override
  String get authSignUpPrivacyNote =>
      'La cuenta solo sirve para verificar tu identidad. En esta versión tu armario se queda en el dispositivo.';

  @override
  String authVerifyBody(Object email) {
    return 'Enviamos un enlace de verificación a $email. Después de abrirlo, toca el botón de abajo.';
  }

  @override
  String get authVerifyCheck => 'Ya lo verifiqué';

  @override
  String get authVerifyLater => 'Más tarde';

  @override
  String get authVerifyLaterNote =>
      'Puedes usar tu armario sin verificar; complétalo luego desde Perfil.';

  @override
  String get authVerifyOk => 'Tu correo está verificado.';

  @override
  String get authVerifyResend => 'Reenviar enlace';

  @override
  String authVerifyResendWait(Object s) {
    return 'Reenviar en $s s';
  }

  @override
  String get authVerifySent => 'Correo de verificación enviado.';

  @override
  String get calendarChangeOutfit => 'Cambiar conjunto';

  @override
  String get calendarConfirmWorn => 'Confirmar como usado';

  @override
  String get calendarDayEmpty => 'No hay plan para este día';

  @override
  String get calendarInvalidDate => 'La fecha no es válida.';

  @override
  String get calendarMonth => 'Mes';

  @override
  String get calendarMore => 'Más herramientas de calendario';

  @override
  String get calendarNext => 'Siguiente';

  @override
  String get calendarNoPlan => 'Sin plan';

  @override
  String get calendarOpenToday => 'Plan de hoy';

  @override
  String get calendarOutfitRemoved =>
      'Este conjunto se eliminó; se muestra su vista guardada.';

  @override
  String get calendarPickOutfit => 'Elegir conjunto guardado';

  @override
  String calendarPlannedFor(Object date) {
    return 'Planificado para el $date';
  }

  @override
  String get calendarPrevious => 'Anterior';

  @override
  String get calendarReminder => 'Recordatorio del plan';

  @override
  String calendarReminderAt(Object time) {
    return 'Programado a las $time';
  }

  @override
  String calendarReminderBody(Object name) {
    return 'Tu conjunto planificado: $name';
  }

  @override
  String get calendarReminderHint =>
      'Opcional; al activarlo se pide permiso de notificaciones.';

  @override
  String get calendarReminderPast =>
      'No se puede programar un recordatorio en el pasado.';

  @override
  String get calendarReminderPermission =>
      'Los recordatorios necesitan permiso de notificaciones. Puedes darlo en los ajustes; sin él no se envía nada.';

  @override
  String get calendarReminderSet => 'Recordatorio programado';

  @override
  String get calendarReminderTitle => 'Conjunto de hoy';

  @override
  String get calendarReminderTime => 'Hora del recordatorio';

  @override
  String get calendarRemovePlan => 'Quitar plan';

  @override
  String get calendarRemovePlanMessage =>
      'Se quitará el plan de este día. El conjunto no se elimina.';

  @override
  String get calendarRemovePlanWornMessage =>
      'Al quitar el plan también se deshacen los registros de uso de este día.';

  @override
  String get calendarStatusPlanned => 'Planificado';

  @override
  String get calendarStatusWorn => 'Usado';

  @override
  String get calendarUndoWorn => 'Deshacer confirmación';

  @override
  String get calendarWeek => 'Semana';

  @override
  String get calendarWornDone => 'Marcado como usado; recuentos actualizados.';

  @override
  String get calendarWornFuture => 'Podrás confirmarlo cuando llegue el día.';

  @override
  String get calendarWornLocked =>
      'Un plan usado no se puede cambiar; deshaz primero la confirmación.';

  @override
  String get catAccessories => 'Otros accesorios';

  @override
  String get catBags => 'Bolsos';

  @override
  String get catBelts => 'Cinturones';

  @override
  String get catBottoms => 'Partes de abajo';

  @override
  String get catBottomsJeans => 'Vaqueros';

  @override
  String get catBottomsLeggings => 'Mallas';

  @override
  String get catBottomsShorts => 'Pantalón corto';

  @override
  String get catBottomsTrousers => 'Pantalón';

  @override
  String get catDresses => 'Vestidos';

  @override
  String get catJewelry => 'Joyas';

  @override
  String get catJumpsuits => 'Monos';

  @override
  String get catOuterwear => 'Ropa de abrigo';

  @override
  String get catOuterwearBlazer => 'Blazer';

  @override
  String get catOuterwearCoat => 'Abrigo';

  @override
  String get catOuterwearJacket => 'Chaqueta';

  @override
  String get catOuterwearTrench => 'Gabardina';

  @override
  String get catScarves => 'Pañuelos';

  @override
  String get catShoes => 'Zapatos';

  @override
  String get catShoesBoots => 'Botas';

  @override
  String get catShoesFlats => 'Bailarinas';

  @override
  String get catShoesHeels => 'Tacones';

  @override
  String get catShoesLoafers => 'Mocasines';

  @override
  String get catShoesSandals => 'Sandalias';

  @override
  String get catShoesSneakers => 'Zapatillas';

  @override
  String get catSkirts => 'Faldas';

  @override
  String get catSuits => 'Trajes';

  @override
  String get catTies => 'Corbatas';

  @override
  String get catTops => 'Partes de arriba';

  @override
  String get catTopsBlouse => 'Blusa';

  @override
  String get catTopsCardigan => 'Cárdigan';

  @override
  String get catTopsShirt => 'Camisa';

  @override
  String get catTopsSweater => 'Jersey';

  @override
  String get catTopsTshirt => 'Camiseta';

  @override
  String get catWatches => 'Relojes';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorBlack => 'Negro';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorBrown => 'Marrón';

  @override
  String get colorBurgundy => 'Burdeos';

  @override
  String get colorCamel => 'Camel';

  @override
  String get colorCharcoal => 'Antracita';

  @override
  String get colorCobalt => 'Azul cobalto';

  @override
  String get colorCopper => 'Cobre';

  @override
  String get colorCoral => 'Coral';

  @override
  String get colorCream => 'Crema';

  @override
  String get colorDenim => 'Azul vaquero';

  @override
  String get colorEmerald => 'Esmeralda';

  @override
  String get colorFuchsia => 'Fucsia';

  @override
  String get colorGold => 'Dorado';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorGrey => 'Gris';

  @override
  String get colorIndigo => 'Índigo';

  @override
  String get colorKhaki => 'Caqui';

  @override
  String get colorLavender => 'Lavanda';

  @override
  String get colorLightblue => 'Azul claro';

  @override
  String get colorLightgrey => 'Gris claro';

  @override
  String get colorLilac => 'Lila';

  @override
  String get colorMint => 'Menta';

  @override
  String get colorMustard => 'Mostaza';

  @override
  String get colorNavy => 'Azul marino';

  @override
  String get colorOlive => 'Oliva';

  @override
  String get colorOrange => 'Naranja';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorPowderpink => 'Rosa empolvado';

  @override
  String get colorPurple => 'Morado';

  @override
  String get colorRed => 'Rojo';

  @override
  String get colorSalmon => 'Salmón';

  @override
  String get colorSilver => 'Plateado';

  @override
  String get colorTaupe => 'Topo';

  @override
  String get colorTeal => 'Verde azulado';

  @override
  String get colorTerracotta => 'Terracota';

  @override
  String get colorTurquoise => 'Turquesa';

  @override
  String get colorWhite => 'Blanco';

  @override
  String get colorYellow => 'Amarillo';

  @override
  String get colorfamilyBlue => 'Azules';

  @override
  String get colorfamilyBrown => 'Marrones';

  @override
  String get colorfamilyGreen => 'Verdes';

  @override
  String get colorfamilyNeutral => 'Neutro';

  @override
  String get colorfamilyOrange => 'Naranjas';

  @override
  String get colorfamilyPink => 'Rosas';

  @override
  String get colorfamilyPurple => 'Morados';

  @override
  String get colorfamilyRed => 'Rojos';

  @override
  String get colorfamilyYellow => 'Amarillos';

  @override
  String get comingSoonBody =>
      'Esta función estará disponible en una próxima actualización.';

  @override
  String get comingSoonInterest => 'Me interesa';

  @override
  String get comingSoonInterestHint =>
      'Esta elección se guarda solo en este dispositivo y no se envía a ningún sitio.';

  @override
  String get comingSoonInterestRemovedSnack => 'Interés eliminado.';

  @override
  String get comingSoonInterestSaved => 'Interés guardado';

  @override
  String get comingSoonInterestSnack =>
      'Tu interés se guardó en este dispositivo.';

  @override
  String get comingSoonLabel => 'Muy pronto';

  @override
  String get commonAdd => 'Añadir';

  @override
  String get commonApply => 'Aplicar';

  @override
  String get commonBack => 'Volver';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClear => 'Borrar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonComingSoon => 'Próximamente';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonDeleted => 'Eliminado';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonFavorite => 'Favorito';

  @override
  String get commonFavorites => 'Favoritos';

  @override
  String get commonFilter => 'Filtrar';

  @override
  String get commonLoading => 'Cargando';

  @override
  String get commonNo => 'No';

  @override
  String get commonNone => 'Ninguno';

  @override
  String get commonNotCalculable => 'Aún no se puede calcular';

  @override
  String get commonNotifications => 'Notificaciones';

  @override
  String get commonOptional => 'Opcional';

  @override
  String get commonRequired => 'Campo obligatorio';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonSaved => 'Guardado';

  @override
  String get commonSearch => 'Buscar';

  @override
  String get commonSeeAll => 'Ver todo';

  @override
  String get commonSkip => 'Omitir';

  @override
  String get commonToday => 'Hoy';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonUnknown => 'Desconocido';

  @override
  String get commonYes => 'Sí';

  @override
  String get featureAuthReset => 'Restablecer contraseña';

  @override
  String get featureAuthSignIn => 'Iniciar sesión';

  @override
  String get featureAuthSignUp => 'Registrarse';

  @override
  String get featureAuthVerify => 'Verificación de correo';

  @override
  String get featureCalendar => 'Calendario';

  @override
  String get featureCalendarDay => 'Plan del día';

  @override
  String get featureCalendarJournal => 'Diario de estilo';

  @override
  String get featureCalendarJournalDesc =>
      'Registra lo que usaste con notas y fotos.';

  @override
  String get featureCalendarWeather => 'Clima';

  @override
  String get featureCalendarWeatherDesc => 'Ve tus planes junto al pronóstico.';

  @override
  String get featureCalendarWeekPlan => 'Plan semanal';

  @override
  String get featureCalendarWeekPlanDesc =>
      'Planifica todos los conjuntos de la semana de una vez.';

  @override
  String get featureDailyStyle => 'Estilo del día';

  @override
  String get featureDailyStyleDesc =>
      'Cada mañana, una sugerencia personal de tu armario.';

  @override
  String get featureInspiration => 'Tablero de inspiración';

  @override
  String get featureInspirationDesc =>
      'Reúne looks que te gustan y combínalos con tu armario.';

  @override
  String get featureNotifications => 'Centro de notificaciones';

  @override
  String get featureOnboarding => 'Introducción';

  @override
  String get featureOnboardingStyle => 'Preferencias de estilo';

  @override
  String get featureOutfitDetail => 'Detalle del conjunto';

  @override
  String get featureOutfitEdit => 'Editar conjunto';

  @override
  String get featureOutfitsAccessories => 'Ideas de accesorios';

  @override
  String get featureOutfitsAccessoriesDesc =>
      'Encuentra accesorios que completen tu conjunto.';

  @override
  String get featureOutfitsCouple => 'Conjuntos en pareja';

  @override
  String get featureOutfitsCoupleDesc => 'Planifiquen looks a juego juntos.';

  @override
  String get featureOutfitsCreate => 'Crear conjunto';

  @override
  String get featureOutfitsMood => 'Según el ánimo';

  @override
  String get featureOutfitsMoodDesc =>
      'Ideas de conjuntos según tu ánimo de hoy.';

  @override
  String get featureOutfitsOneFive => '1 prenda, 5 conjuntos';

  @override
  String get featureOutfitsOneFiveDesc =>
      'Descubre cinco conjuntos con una sola prenda.';

  @override
  String get featureOutfitsPoll => 'Encuesta de conjunto';

  @override
  String get featureOutfitsPollDesc => 'Pregunta a tus amigos cuál ponerte.';

  @override
  String get featureOutfitsRecreate => 'Recrear un look';

  @override
  String get featureOutfitsRecreateDesc =>
      'Recrea un look con tu propio armario.';

  @override
  String get featureOutfitsRefresh => 'Renovar conjuntos';

  @override
  String get featureOutfitsRefreshDesc =>
      'Nuevos toques para tus conjuntos habituales.';

  @override
  String get featureOutfitsReplace => 'Cambiar una prenda';

  @override
  String get featureOutfitsReplaceDesc =>
      'Encuentra una alternativa para una prenda.';

  @override
  String get featureOutfitsSuggestAdvanced => 'Según el clima';

  @override
  String get featureOutfitsSuggestAdvancedDesc =>
      'Sugerencias que aprenden del clima, eventos y tus gustos.';

  @override
  String get featureOutfitsSuggestBasic => 'Conjunto inteligente';

  @override
  String get featureOutfitsSuggestBasicDesc =>
      'Ideas basadas en reglas de tu armario';

  @override
  String get featureOutfitsTryOn => 'Prueba virtual';

  @override
  String get featureOutfitsTryOnDesc =>
      'Mira un conjunto puesto antes de usarlo.';

  @override
  String get featureProfileAccount => 'Cuenta';

  @override
  String get featureProfileAppearance => 'Tema y apariencia';

  @override
  String get featureProfileColorAnalysis => 'Análisis de color';

  @override
  String get featureProfileColorAnalysisDesc =>
      'Descubre la paleta de colores que mejor te sienta.';

  @override
  String get featureProfileFamily => 'Familia';

  @override
  String get featureProfileFamilyDesc =>
      'Gestiona los armarios de la familia por separado y con seguridad.';

  @override
  String get featureProfilePermissions => 'Permisos';

  @override
  String get featureProfilePremium => 'Premium';

  @override
  String get featureProfilePremiumDesc =>
      'Cuota extra para IA avanzada y análisis intensivos.';

  @override
  String get featureProfilePrivacy => 'Privacidad y datos';

  @override
  String get featureProfileSettings => 'Ajustes';

  @override
  String get featureProfileSizes => 'Mis tallas';

  @override
  String get featureProfileSizesDesc =>
      'Guarda tus medidas y tallas por marca.';

  @override
  String get featureProfileStatsAdvanced => 'Puntuación de salud del armario';

  @override
  String get featureProfileStatsAdvancedDesc =>
      'Mide el equilibrio y eficiencia de uso de tu armario.';

  @override
  String get featureProfileStatsBasic => 'Análisis del armario';

  @override
  String get featureProfileStatsBasicDesc => 'Uso y costes';

  @override
  String get featureProfileStyleAdvanced => 'Perfil de estilo avanzado';

  @override
  String get featureProfileStyleAdvancedDesc =>
      'Sugerencias más precisas según silueta, colores y estilo.';

  @override
  String get featureProfileStyleBasic => 'Mi perfil de estilo';

  @override
  String get featureProfileSupport => 'Soporte';

  @override
  String get featureProfileSync => 'Sincronización en la nube';

  @override
  String get featureProfileSyncDesc =>
      'Sincroniza tu armario entre dispositivos de forma segura.';

  @override
  String get featureShopping => 'Lista de compras';

  @override
  String get featureShoppingDesc => 'Planifica necesidades y deseos.';

  @override
  String get featureShoppingAdd => 'Añadir a la lista';

  @override
  String get featureShoppingAnalyze => 'Analizar antes de comprar';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Descubre cuántos conjuntos crearía una prenda con tu armario antes de comprar.';

  @override
  String get featureShoppingItem => 'Elemento de la lista';

  @override
  String get featureSpecialEvents => 'Eventos especiales';

  @override
  String get featureSpecialEventsDesc =>
      'Planifica conjuntos para bodas, reuniones y otros eventos.';

  @override
  String get featureStyleChat => 'Asistente de estilo';

  @override
  String get featureStyleChatDesc =>
      'Pregunta por texto o voz y recibe respuestas según tu armario.';

  @override
  String get featureStyleWorldDesc =>
      'Comparte conjuntos, inspírate y recrea looks con tu armario.';

  @override
  String get featureStyleWorldAdvice => 'Consejo de estilo';

  @override
  String get featureStyleWorldAdviceDesc =>
      'Pide opinión a la comunidad de forma moderada.';

  @override
  String get featureStyleWorldAffiliate => 'Enlaces de productos';

  @override
  String get featureStyleWorldAffiliateDesc =>
      'Enlaces claramente indicados a productos de publicaciones.';

  @override
  String get featureStyleWorldBadges => 'Insignias';

  @override
  String get featureStyleWorldBadgesDesc => 'Gana insignias por tus aportes.';

  @override
  String get featureStyleWorldBattles => 'Duelos de conjuntos';

  @override
  String get featureStyleWorldBattlesDesc =>
      'Dos conjuntos se enfrentan; decide la comunidad.';

  @override
  String get featureStyleWorldBrands => 'Perfiles de marcas';

  @override
  String get featureStyleWorldBrandsDesc => 'Explora colecciones de marcas.';

  @override
  String get featureStyleWorldBudget => 'Adaptar presupuesto y estilo';

  @override
  String get featureStyleWorldBudgetDesc =>
      'Adapta un look a tu presupuesto y estilo.';

  @override
  String get featureStyleWorldChallenges => 'Retos';

  @override
  String get featureStyleWorldChallengesDesc =>
      'Participa en retos de estilo temáticos.';

  @override
  String get featureStyleWorldClubs => 'Clubes de estilo';

  @override
  String get featureStyleWorldClubsDesc => 'Comunidades con intereses comunes.';

  @override
  String get featureStyleWorldCollab => 'Conjunto colaborativo';

  @override
  String get featureStyleWorldCollabDesc =>
      'Crea un conjunto junto con un amigo.';

  @override
  String get featureStyleWorldCollections => 'Colecciones';

  @override
  String get featureStyleWorldCollectionsDesc =>
      'Guarda tus conjuntos favoritos en colecciones.';

  @override
  String get featureStyleWorldCreator => 'Estadísticas de creador';

  @override
  String get featureStyleWorldCreatorDesc =>
      'Ve el alcance y la interacción de tus publicaciones.';

  @override
  String get featureStyleWorldFollowing => 'Siguiendo';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Publicaciones de quienes sigues.';

  @override
  String get featureStyleWorldLineage => 'Linaje del conjunto';

  @override
  String get featureStyleWorldLineageDesc =>
      'Sigue cómo se ha reinterpretado un conjunto.';

  @override
  String get featureStyleWorldPost => 'Publicación';

  @override
  String get featureStyleWorldPostDesc => 'Detalles, prendas y comentarios.';

  @override
  String get featureStyleWorldPrivacy => 'Privacidad social';

  @override
  String get featureStyleWorldPrivacyDesc => 'Tú decides quién puede verte.';

  @override
  String get featureStyleWorldPublish => 'Publicar';

  @override
  String get featureStyleWorldPublishDesc =>
      'Comparte tu conjunto de forma segura con los datos que elijas.';

  @override
  String get featureStyleWorldRemix => 'Remix';

  @override
  String get featureStyleWorldRemixDesc =>
      'Reinterpreta una publicación con tu armario.';

  @override
  String get featureStyleWorldReport => 'Denunciar y bloquear';

  @override
  String get featureStyleWorldReportDesc =>
      'Denuncia contenido inapropiado y bloquea personas.';

  @override
  String get featureStyleWorldSearch => 'Búsqueda';

  @override
  String get featureStyleWorldSearchDesc =>
      'Busca conjuntos por color, estilo y presupuesto.';

  @override
  String get featureStyleWorldTrends => 'Tendencias';

  @override
  String get featureStyleWorldTrendsDesc =>
      'Los estilos destacados de la comunidad.';

  @override
  String get featureStyleWorldTryOn => 'Probar una publicación';

  @override
  String get featureStyleWorldTryOnDesc =>
      'Mira virtualmente un look sobre ti.';

  @override
  String get featureStyleWorldUser => 'Perfil de usuario';

  @override
  String get featureStyleWorldUserDesc =>
      'Publicaciones, colecciones y seguidores.';

  @override
  String get featureStyleWorldWardrobeMatch => 'Explorar con mi armario';

  @override
  String get featureStyleWorldWardrobeMatchDesc =>
      'Ve publicaciones que puedes recrear con tus prendas.';

  @override
  String get featureTravel => 'Maleta';

  @override
  String get featureTravelDesc =>
      'Crea una lista de maleta según la duración del viaje.';

  @override
  String get featureWardrobeAdd => 'Añadir prenda';

  @override
  String get featureWardrobeAddDesc => 'Añade rápido con una foto';

  @override
  String get featureWardrobeArchive => 'Archivo';

  @override
  String get featureWardrobeArchiveDesc =>
      'Gestiona en un archivo aparte las prendas que no usas.';

  @override
  String get featureWardrobeBatch => 'Añadir en lote';

  @override
  String get featureWardrobeCapsule => 'Armario cápsula';

  @override
  String get featureWardrobeCapsuleDesc =>
      'Crea una selección pequeña que forme muchos conjuntos.';

  @override
  String get featureWardrobeCareAdvanced => 'Cuidado avanzado';

  @override
  String get featureWardrobeCareAdvancedDesc =>
      'Instrucciones de lavado y recordatorios de cuidado.';

  @override
  String get featureWardrobeCareBasic => 'Cuidado y colada';

  @override
  String get featureWardrobeChallenges => 'Retos de armario';

  @override
  String get featureWardrobeChallengesDesc =>
      'Retos divertidos para usar prendas olvidadas.';

  @override
  String get featureWardrobeFilter => 'Filtros';

  @override
  String get featureWardrobeImport => 'Importar';

  @override
  String get featureWardrobeImportDesc =>
      'Trae tu armario desde otras fuentes.';

  @override
  String get featureWardrobeItem => 'Detalle de la prenda';

  @override
  String get featureWardrobeItemEdit => 'Editar prenda';

  @override
  String get featureWardrobeLocations => 'Ubicaciones';

  @override
  String get featureWardrobeLocationsDesc =>
      'Gestiona varios armarios y ubicaciones por separado.';

  @override
  String get featureWardrobeOptimize => 'Optimizar armario';

  @override
  String get featureWardrobeOptimizeDesc =>
      'Descubre prendas poco usadas y las que faltan.';

  @override
  String get featureWelcomeAuth => 'Bienvenida';

  @override
  String get featureWelcomeLanguage => 'Idioma';

  @override
  String get homeDayNone => 'Sin plan';

  @override
  String get homeGreeting => '¿Qué me pongo hoy?';

  @override
  String get homeGuideBody => 'Tu armario está vacío. Empecemos en tres pasos:';

  @override
  String get homeGuideStep1 => 'Añade tu primera prenda';

  @override
  String get homeGuideStep1Desc => 'Haz una foto o elige de la galería.';

  @override
  String get homeGuideStep2 => 'Añade varias a la vez';

  @override
  String get homeGuideStep2Desc => 'Procesa varias fotos de una vez.';

  @override
  String get homeGuideStep3 => 'Crea tu primer conjunto';

  @override
  String get homeGuideStep3Desc => 'Combina prendas y planifícalas.';

  @override
  String get homeGuideTitle => 'Primeros pasos';

  @override
  String get homeOutfitUnnamed => 'Conjunto sin nombre';

  @override
  String get homePlanToday => 'Planificar hoy';

  @override
  String get homePlanned => 'Planificado';

  @override
  String get homeQuickAdd => 'Añadir rápido';

  @override
  String get homeTodayNone => 'No hay conjunto planificado para hoy.';

  @override
  String get homeTodayOutfit => 'Conjunto de hoy';

  @override
  String get homeTools => 'Herramientas';

  @override
  String homeUnread(Object count) {
    return '$count notificaciones sin leer';
  }

  @override
  String get homeWeek => 'Esta semana';

  @override
  String homeWeekSummary(Object planned, Object worn) {
    return '$planned días planificados, $worn usados';
  }

  @override
  String get homeWorn => 'Usado';

  @override
  String get notifClear => 'Borrar todo';

  @override
  String get notifClearConfirm =>
      'Se eliminarán todas las notificaciones de este dispositivo.';

  @override
  String get notifEmptyBody =>
      'Aquí aparecen recordatorios y avisos. No se envía nada sin tu permiso.';

  @override
  String get notifEmptyTitle => 'Sin notificaciones';

  @override
  String get notifMarkAllRead => 'Marcar todo como leído';

  @override
  String get notifMenu => 'Opciones de notificación';

  @override
  String get notifReminderSettings => 'Ajustes de recordatorios';

  @override
  String get occasionDaily => 'Diario';

  @override
  String get occasionHome => 'Casa';

  @override
  String get occasionSpecial => 'Ocasión especial';

  @override
  String get occasionSport => 'Deporte';

  @override
  String get occasionWork => 'Trabajo';

  @override
  String get onbAuthGuest => 'Continuar como invitado';

  @override
  String get onbAuthGuestNote =>
      'En modo invitado tu armario se guarda solo en este dispositivo. Si creas una cuenta después, podrás transferirlo con seguridad.';

  @override
  String get onbAuthSubtitle =>
      'La membresía es gratuita. También puedes usar la app sin cuenta.';

  @override
  String get onbAuthTitle => '¡Bienvenida!';

  @override
  String get onbGenderFemale => 'Mujer';

  @override
  String get onbGenderMale => 'Hombre';

  @override
  String get onbGenderNeutral => 'Neutro';

  @override
  String get onbGenderNone => 'Prefiero no decirlo';

  @override
  String get onbLanguageSubtitle => 'Puedes cambiarlo después en Ajustes.';

  @override
  String get onbLanguageTitle => 'Elige tu idioma';

  @override
  String get onbPage1Body =>
      'Añade tu ropa con una foto y ordénala por categoría, color y estado.';

  @override
  String get onbPage1Title => 'Tu armario en el bolsillo';

  @override
  String get onbPage2Body =>
      'Combina tú mismo o recibe sugerencias basadas en reglas claras.';

  @override
  String get onbPage2Title => 'Crea tus conjuntos';

  @override
  String get onbPage3Body =>
      'Planifica en el calendario, confirma lo que usas y ve tu uso real.';

  @override
  String get onbPage3Title => 'Planifica tu semana';

  @override
  String onbPageOf(Object n, Object total) {
    return 'Página $n de $total';
  }

  @override
  String get onbStart => 'Empezar';

  @override
  String get onbStyleGender => 'Género (opcional)';

  @override
  String get onbStyleGenderNote =>
      'Solo sugiere una apariencia por defecto. Nunca se ocultan categorías; puedes cambiarla cuando quieras.';

  @override
  String get onbStyleIntro =>
      'Todo es opcional y se guarda solo en este dispositivo. Sirve para adaptar sugerencias y apariencia.';

  @override
  String get outfitAddAccessory => 'Añadir accesorio';

  @override
  String get outfitChoose => 'Elegir prenda';

  @override
  String get outfitCopy => 'Copiar';

  @override
  String get outfitDeleteMessage =>
      'Tus prendas siguen en el armario. Los planes pasados se conservan.';

  @override
  String get outfitDeleteTitle => '¿Eliminar el conjunto?';

  @override
  String get outfitHistory => 'Historial de uso';

  @override
  String get outfitHistoryEmpty => 'Este conjunto aún no se ha usado.';

  @override
  String get outfitModeOnePiece => 'Pieza única';

  @override
  String get outfitModeSeparates => 'Parte de arriba + abajo';

  @override
  String get outfitMore => 'Más acciones';

  @override
  String get outfitMoveDown => 'Bajar';

  @override
  String get outfitMoveUp => 'Subir';

  @override
  String get outfitName => 'Nombre del conjunto';

  @override
  String get outfitNameHint => 'p. ej. Lunes de oficina';

  @override
  String get outfitNoAccessories => 'Sin accesorios (opcional).';

  @override
  String get outfitNotFound => 'Conjunto no encontrado';

  @override
  String get outfitNote => 'Nota';

  @override
  String get outfitPickGarment => 'Elegir prenda';

  @override
  String get outfitPickerEmpty => 'No hay prendas para este hueco';

  @override
  String get outfitPickerEmptyHint =>
      'Añade prendas o muestra todas las categorías.';

  @override
  String get outfitPickerShowAll => 'Mostrar todas las categorías';

  @override
  String get outfitPieces => 'Prendas';

  @override
  String outfitPiecesCount(Object count) {
    return '$count prendas';
  }

  @override
  String get outfitPlanToCalendar => 'Planificar';

  @override
  String get outfitRemovedFromCloset => 'Eliminada del armario';

  @override
  String get outfitSaved => 'Conjunto guardado';

  @override
  String get outfitUnnamedGarment => 'Prenda sin nombre';

  @override
  String get outfitUntitled => 'Conjunto sin nombre';

  @override
  String get outfitValidationDuplicate =>
      'No se puede usar la misma prenda dos veces.';

  @override
  String get outfitValidationNeedBase =>
      'Elige una parte de arriba y otra de abajo, o una pieza única (vestido, mono, traje).';

  @override
  String get outfitValidationNeedBottom =>
      'Hay parte de arriba; elige también una de abajo.';

  @override
  String get outfitValidationNeedTop =>
      'Hay parte de abajo; elige también una de arriba.';

  @override
  String outfitWarningNotClean(Object items) {
    return 'Estas prendas no están listas para usar: $items. Aun así puedes guardar.';
  }

  @override
  String get outfitWornToday => 'Lo usé hoy';

  @override
  String get outfitWornTodayDone => 'Registrado como usado hoy';

  @override
  String get outfitWornTodayUndo => 'Usado hoy · deshacer';

  @override
  String get outfitsEmptyMessage =>
      'Crea tu primer conjunto con tu armario o pide una sugerencia.';

  @override
  String get outfitsEmptyTitle => 'Aún no hay conjuntos';

  @override
  String get outfitsEmptyFavTitle => 'No hay conjuntos favoritos';

  @override
  String get outfitsModes => 'Modos de conjunto';

  @override
  String get outfitsMoreModes => 'Más herramientas';

  @override
  String get outfitsSaved => 'Conjuntos guardados';

  @override
  String get patternChecked => 'Cuadros';

  @override
  String get patternDotted => 'Lunares';

  @override
  String get patternFloral => 'Floral';

  @override
  String get patternOther => 'Otro';

  @override
  String get patternPrinted => 'Estampado';

  @override
  String get patternSolid => 'Liso';

  @override
  String get patternStriped => 'Rayas';

  @override
  String get permCamera => 'Cámara';

  @override
  String get permCameraBody =>
      'Solo se pide cuando quieres hacer una foto de una prenda.';

  @override
  String get permGranted => 'Permitido';

  @override
  String get permIntro =>
      'Los permisos se piden solo al usar la función y puedes cambiarlos en ajustes del sistema.';

  @override
  String get permLocation => 'Ubicación';

  @override
  String get permLocationBody => 'En esta versión no se usa la ubicación.';

  @override
  String get permNotGranted => 'No permitido';

  @override
  String get permNotifications => 'Notificaciones';

  @override
  String get permNotificationsBody =>
      'Solo se pide al activar los recordatorios.';

  @override
  String get permPhotos => 'Selector de fotos';

  @override
  String get permPhotosBody =>
      'Se usa el selector del sistema; no se pide acceso completo a la galería. Solo se copian las fotos elegidas.';

  @override
  String get privacyAccountBody =>
      'Si creas una cuenta, solo los datos de identidad (correo, verificación) se guardan en el servicio de autenticación (Firebase Authentication). En modo invitado no se envía nada.';

  @override
  String get privacyAccountTitle => 'Datos de la cuenta';

  @override
  String get privacyAiBody =>
      'Tus fotos y tu armario no se envían a ningún servicio de IA ni de analítica. Las sugerencias se calculan en el dispositivo. La nube y la IA requerirán después consentimientos separados.';

  @override
  String get privacyAiTitle => 'IA y analítica';

  @override
  String get privacyDeleteLocal => 'Borrar datos locales';

  @override
  String get privacyDeleteLocalBody =>
      'Se borran todas las prendas, fotos, conjuntos, planes y listas del perfil activo en este dispositivo. Tu cuenta no se elimina.';

  @override
  String get privacyDeleteLocalConfirm =>
      'No se puede deshacer. Quizá quieras exportar tus datos antes.';

  @override
  String get privacyDeleteLocalDone => 'Datos locales borrados.';

  @override
  String get privacyExport => 'Exportar mis datos';

  @override
  String get privacyExportBody =>
      'Todos tus registros se preparan como archivo JSON legible y se abre el menú de compartir.';

  @override
  String get privacyExportFailed => 'No se pudo crear la exportación.';

  @override
  String get privacyExportPhotos => 'Incluir fotos';

  @override
  String get privacyExportReady => 'El archivo de exportación está listo.';

  @override
  String get privacyExportSubject => 'Exportación de datos';

  @override
  String get privacyFullPolicy => 'Política de privacidad completa';

  @override
  String get privacyPhotosBody =>
      'Las fotos se guardan en la carpeta privada de la app; se eliminan los datos de ubicación (EXIF). No se pide acceso general a la galería; solo se usan las fotos que eliges.';

  @override
  String get privacyPhotosTitle => 'Fotos';

  @override
  String get privacyRightsBody =>
      'Puedes exportar tus datos, borrar los datos locales y eliminar tu cuenta de forma permanente.';

  @override
  String get privacyRightsTitle => 'Tú tienes el control';

  @override
  String get privacyWhereBody =>
      'En esta versión tu armario, conjuntos, planes, lista de compras y preferencias se guardan solo en este dispositivo. Aún no hay sincronización en la nube.';

  @override
  String get privacyWhereTitle => '¿Dónde están tus datos?';

  @override
  String get profileFavoriteColors => 'Colores favoritos';

  @override
  String get profileGuest => 'Invitado';

  @override
  String get profileGuestNote => 'Tus datos están solo en este dispositivo.';

  @override
  String get profileNotVerified => 'Correo no verificado';

  @override
  String get profileSectionAccount => 'Cuenta';

  @override
  String get profileSectionAnalysis => 'Análisis';

  @override
  String get profileSectionFamily => 'Familia';

  @override
  String get profileSectionPremium => 'Premium';

  @override
  String get profileSectionPrivacy => 'Privacidad y permisos';

  @override
  String get profileSectionSettings => 'Ajustes';

  @override
  String get profileSectionStyle => 'Estilo';

  @override
  String get profileSectionSupport => 'Soporte';

  @override
  String get profileSignedIn => 'Sesión iniciada';

  @override
  String get profileSizeBottom => 'Talla inferior';

  @override
  String get profileSizeBottomHelp =>
      'Para lo que llevas de cintura para abajo: pantalones, vaqueros, faldas y shorts. Para vaqueros: cintura/largo (30/32).';

  @override
  String get profileSizeBottomHint => 'p. ej.: M, 38 o 30/32';

  @override
  String get profileSizeShoe => 'Número de calzado';

  @override
  String get profileSizeShoeHelp =>
      'Tu número para zapatos, botas y zapatillas.';

  @override
  String get profileSizeShoeHint => 'p. ej.: 38 o 42,5';

  @override
  String get profileSizeTop => 'Talla superior';

  @override
  String get profileSizeTopHelp =>
      'Para lo que llevas de cintura para arriba: camisetas, camisas, blusas, jerséis, chaquetas y abrigos.';

  @override
  String get profileSizeTopHint => 'p. ej.: M o 38';

  @override
  String get profileSizes => 'Tallas';

  @override
  String get profileStyleTags => 'Mi estilo';

  @override
  String get profileTagBohemian => 'Bohemio';

  @override
  String get profileTagBusiness => 'Formal de oficina';

  @override
  String get profileTagCasual => 'Casual';

  @override
  String get profileTagClassic => 'Clásico';

  @override
  String get profileTagElegant => 'Elegante';

  @override
  String get profileTagMinimal => 'Minimalista';

  @override
  String get profileTagRomantic => 'Romántico';

  @override
  String get profileTagSporty => 'Deportivo';

  @override
  String get profileTagStreetwear => 'Urbano';

  @override
  String get profileTagVintage => 'Vintage';

  @override
  String get ruleAccessoryAdded =>
      'Se añadió un accesorio que mantiene la armonía.';

  @override
  String get ruleAlreadySaved => 'Ya guardado';

  @override
  String get ruleAnchor => 'Incluye tu prenda fija.';

  @override
  String get ruleClean => 'Todas las prendas están limpias y listas.';

  @override
  String get ruleColorAllNeutral => 'Los colores neutros siempre combinan.';

  @override
  String get ruleColorAnalogous =>
      'Colores vecinos (análogos) en la rueda de color.';

  @override
  String get ruleColorClash => 'Estos dos colores de acento chocan.';

  @override
  String get ruleColorComplementary => 'Colores opuestos (complementarios).';

  @override
  String get ruleColorMonochromeWithNeutrals =>
      'Una familia de color equilibrada con neutros.';

  @override
  String get ruleColorTooMany => 'Más de dos colores de acento.';

  @override
  String get ruleFresh => 'Aún no has usado estas prendas.';

  @override
  String ruleMissingAnchorNotClean(Object status) {
    return 'Tu prenda fija no está lista ($status).';
  }

  @override
  String get ruleMissingAnchorUnavailable =>
      'Tu prenda fija ya no está en el armario.';

  @override
  String get ruleMissingBase =>
      'Se necesita parte de arriba + abajo limpias o una pieza única.';

  @override
  String get ruleMissingColor =>
      'Hay prendas adecuadas, pero sus colores no combinan.';

  @override
  String ruleMissingDirty(Object slot) {
    return 'Todas las prendas están sucias, lavándose o en reparación: $slot.';
  }

  @override
  String ruleMissingNone(Object slot) {
    return 'No hay prendas en el armario: $slot.';
  }

  @override
  String ruleMissingOccasion(Object slot) {
    return 'No hay prendas para la ocasión elegida: $slot.';
  }

  @override
  String get ruleMissingRepeat =>
      'Todos los conjuntos posibles se usaron en los últimos 7 días.';

  @override
  String ruleMissingSeason(Object season, Object slot) {
    return 'No hay prendas para $season: $slot.';
  }

  @override
  String ruleOccasion(Object occasion) {
    return 'Adecuado para: $occasion.';
  }

  @override
  String ruleOuterColdSeason(Object season) {
    return 'Prenda de abrigo añadida para $season.';
  }

  @override
  String ruleSeason(Object season) {
    return 'Prendas adecuadas para $season.';
  }

  @override
  String get seasonAutumn => 'Otoño';

  @override
  String get seasonSpring => 'Primavera';

  @override
  String get seasonSummer => 'Verano';

  @override
  String get seasonWinter => 'Invierno';

  @override
  String get settingsCurrency => 'Moneda';

  @override
  String get settingsCurrencyDefault => 'Moneda predeterminada';

  @override
  String get settingsDensity => 'Densidad';

  @override
  String get settingsDensityDetailed => 'Detallado';

  @override
  String get settingsDensityDetailedDesc =>
      'Visual, tarjetas descriptivas y subcategorías.';

  @override
  String get settingsDensitySimple => 'Sencillo';

  @override
  String get settingsDensitySimpleDesc =>
      'Acciones rápidas y resúmenes breves.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLook => 'Perfil de apariencia';

  @override
  String get settingsLookFeminine => 'Elegante (polvo y champán)';

  @override
  String get settingsLookMasculine => 'Sobrio (marino y antracita)';

  @override
  String get settingsLookNeutral => 'Neutro';

  @override
  String get settingsLookNote =>
      'La apariencia solo cambia colores y densidad. Todas las categorías y funciones son iguales.';

  @override
  String get settingsPreview => 'Vista previa';

  @override
  String get settingsReducedMotion => 'Reducir movimiento';

  @override
  String get settingsReducedMotionDesc =>
      'Desactiva las animaciones de transición.';

  @override
  String get settingsReminderDenied =>
      'Permiso no concedido; los recordatorios siguen desactivados. Puedes permitirlo en ajustes del sistema.';

  @override
  String get settingsReminderDesc =>
      'Notificación local en días planificados. Se pide permiso al activarlo.';

  @override
  String get settingsReminderEnable => 'Recordatorios de plan';

  @override
  String get settingsReminderTime => 'Hora predeterminada';

  @override
  String get settingsReminders => 'Recordatorios';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get shopActions => 'Acciones';

  @override
  String shopBought(Object count) {
    return 'Comprados ($count)';
  }

  @override
  String get shopBudget => 'Presupuesto de compras';

  @override
  String get shopBudgetEmpty => 'No queda nada por comprar.';

  @override
  String get shopBudgetNoPrices =>
      'No hay precios; no se puede calcular el total.';

  @override
  String shopBudgetUnknown(Object count) {
    return '$count artículos sin precio no están incluidos.';
  }

  @override
  String get shopCategory => 'Categoría';

  @override
  String get shopCurrency => 'Moneda';

  @override
  String get shopEmptyBody =>
      'Añade necesidades y deseos para comprar con más conciencia.';

  @override
  String get shopEmptyTitle => 'Tu lista está vacía';

  @override
  String get shopEstPrice => 'Precio estimado';

  @override
  String get shopKindNeed => 'Necesidad';

  @override
  String get shopKindWant => 'Deseo';

  @override
  String get shopMarkBought => 'Marcar como comprado';

  @override
  String get shopName => '¿Qué comprar?';

  @override
  String get shopNotFound => 'No se encontró este elemento.';

  @override
  String get shopNote => 'Nota';

  @override
  String get shopPriceInvalid => 'Introduce un importe válido (ej. 1299,90).';

  @override
  String get shopPriceUnknown => 'Precio desconocido';

  @override
  String get shopPriority => 'Prioridad';

  @override
  String get shopPriority1 => 'Alta';

  @override
  String get shopPriority2 => 'Media';

  @override
  String get shopPriority3 => 'Baja';

  @override
  String shopToBuy(Object count) {
    return 'Por comprar ($count)';
  }

  @override
  String get shopToCloset => 'Pasar al armario';

  @override
  String get shopTransferred => 'En el armario';

  @override
  String get slotAccessory => 'Accesorio';

  @override
  String get slotBottom => 'Parte de abajo';

  @override
  String get slotOnePiece => 'Pieza única';

  @override
  String get slotOuter => 'Capa exterior';

  @override
  String get slotShoes => 'Calzado';

  @override
  String get slotTop => 'Parte de arriba';

  @override
  String get stateErrorMessage =>
      'No se pudo completar la acción. Inténtalo de nuevo.';

  @override
  String get stateErrorTitle => 'Algo salió mal';

  @override
  String get stateNotFoundMessage => 'La página que buscas no existe.';

  @override
  String get stateNotFoundTitle => 'Página no encontrada';

  @override
  String get stateOfflineMessage =>
      'Tu armario y conjuntos siguen funcionando sin conexión. Las acciones de cuenta necesitan conexión.';

  @override
  String get stateOfflineTitle => 'Sin conexión a Internet';

  @override
  String get statePermissionAllow => 'Permitir';

  @override
  String get statePermissionTitle => 'Se necesita permiso';

  @override
  String get stateUnavailableMessage =>
      'Esta sección tiene un problema técnico. Tus datos están a salvo; inténtalo más tarde.';

  @override
  String get stateUnavailableTitle => 'No disponible temporalmente';

  @override
  String get statsAvgCpw => 'Media';

  @override
  String get statsByCategory => 'Por categoría';

  @override
  String get statsByStatus => 'Estado';

  @override
  String get statsCost => 'Coste de compra conocido';

  @override
  String get statsCostPerWear => 'Coste por uso';

  @override
  String get statsCpwNote =>
      'Solo prendas con precio conocido usadas al menos una vez.';

  @override
  String get statsEmptyBody =>
      'Al añadir prendas y confirmar lo que usas, aquí verás estadísticas reales.';

  @override
  String get statsEmptyTitle => 'Aún no hay datos';

  @override
  String get statsKnownCost => 'Total';

  @override
  String get statsLeastWorn => 'Menos usadas';

  @override
  String get statsMostWorn => 'Más usadas';

  @override
  String get statsNeverWorn => 'Nunca usadas';

  @override
  String statsPricedItems(Object count, Object total) {
    return 'Precio conocido de $count de $total prendas.';
  }

  @override
  String get statsStyle => 'Mi perfil de estilo';

  @override
  String get statsStyleEmpty => 'Aún no has añadido preferencias de estilo.';

  @override
  String get statsTotal => 'Prendas totales';

  @override
  String get statsTotalWears => 'Usos registrados';

  @override
  String get statsUsage => 'Uso';

  @override
  String statsWears(Object count) {
    return '$count veces';
  }

  @override
  String get statusClean => 'Limpio';

  @override
  String get statusDirty => 'Sucio';

  @override
  String get statusLaundry => 'En lavado';

  @override
  String get statusRepair => 'En arreglo';

  @override
  String get suggestAdvancedModes => 'Modos avanzados';

  @override
  String get suggestAnchorClear => 'Quitar prenda fija';

  @override
  String get suggestAnchorPick => 'Elegir prenda fija';

  @override
  String suggestAnchorWith(Object name) {
    return 'Fija: $name';
  }

  @override
  String suggestCandidate(Object n) {
    return 'Sugerencia $n';
  }

  @override
  String suggestDefaultName(Object date) {
    return 'Sugerencia · $date';
  }

  @override
  String get suggestDisclaimer =>
      'Las sugerencias no son consejos definitivos; la decisión final es tuya.';

  @override
  String get suggestEmptyMessage =>
      'Añade al menos una parte de arriba, una de abajo (o pieza única) y calzado.';

  @override
  String get suggestEmptyTitle => 'Tu armario está vacío';

  @override
  String get suggestInsufficientTitle =>
      'Ahora no se puede formar un conjunto válido';

  @override
  String get suggestIntro =>
      'Las sugerencias se crean solo en este dispositivo, con prendas limpias y reglas claras. Guardar requiere tu aprobación.';

  @override
  String get suggestOccasion => 'Ocasión';

  @override
  String get suggestOccasionAny => 'Cualquiera';

  @override
  String get suggestPlan => 'Planificar para esta fecha';

  @override
  String get suggestResults => 'Sugerencias';

  @override
  String get suggestSave => 'Guardar como conjunto';

  @override
  String get suggestSeason => 'Temporada';

  @override
  String get suggestView => 'Ver';

  @override
  String get suggestWhy => '¿Por qué este conjunto?';

  @override
  String get supportFaq => 'Preguntas frecuentes';

  @override
  String get supportFaqA1 =>
      'En esta versión tu armario y fotos se guardan solo en tu dispositivo. Con cuenta, solo tus datos de identidad están en el servidor.';

  @override
  String get supportFaqA2 =>
      'La sincronización llegará en una próxima actualización. Por ahora puedes exportar desde Privacidad.';

  @override
  String get supportFaqA3 =>
      'En el dispositivo, con reglas claras de temporada, armonía de color, categoría y limpieza. Sin puntuaciones aleatorias.';

  @override
  String get supportFaqA4 => 'No. La app es gratuita y sin anuncios.';

  @override
  String get supportFaqQ1 => '¿Dónde se guardan mis datos?';

  @override
  String get supportFaqQ2 => '¿Se moverá mi armario si cambio de teléfono?';

  @override
  String get supportFaqQ3 => '¿Cómo se generan las sugerencias?';

  @override
  String get supportFaqQ4 => '¿La app es de pago?';

  @override
  String get supportIntro =>
      'Escríbenos con preguntas, sugerencias o para informar de un problema.';

  @override
  String get supportNoMailApp => 'No se pudo abrir una app de correo.';

  @override
  String supportVersion(Object v) {
    return 'Versión: $v';
  }

  @override
  String get swAffiliateDisclosure =>
      'Esta publicación contiene enlaces de productos; quien la creó puede recibir comisión.';

  @override
  String get swBrandPlaceholderBody =>
      'Aquí aparecerán perfiles de marcas verificadas.';

  @override
  String get swBrandPlaceholderTitle => 'Espacio de marca';

  @override
  String get swBrandUnknown => 'Marca no indicada';

  @override
  String get swComment => 'Comentar';

  @override
  String get swFieldBrand => 'Marca';

  @override
  String get swFieldPhoto => 'Foto';

  @override
  String get swFieldPrice => 'Precio';

  @override
  String get swFieldSize => 'Talla';

  @override
  String get swFollow => 'Seguir';

  @override
  String get swItems => 'Prendas';

  @override
  String get swLike => 'Me gusta';

  @override
  String get swPriceUnknown => 'Precio no compartido';

  @override
  String get swPublishButton => 'Publicar';

  @override
  String get swPublishCopyNotice =>
      'Otros pueden copiar las publicaciones públicas. Tu armario, tallas y familia son privados por defecto; solo se comparte una copia de los campos que elijas.';

  @override
  String get swPublishFields => 'Datos a compartir';

  @override
  String get swPublishTitle => 'Comparte tu conjunto';

  @override
  String get swRecreateCta => 'Crear con mi armario';

  @override
  String get swReport => 'Denunciar';

  @override
  String get swSave => 'Guardar';

  @override
  String get swShare => 'Compartir';

  @override
  String get swSizeUnknown => 'Talla no indicada';

  @override
  String get swTabExplore => 'Explorar';

  @override
  String get swTotalPrice => 'Precio total';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabOutfits => 'Conjuntos';

  @override
  String get tabProfile => 'Perfil';

  @override
  String get tabStyleWorld => 'Mundo de Estilo';

  @override
  String get tabWardrobe => 'Mi armario';

  @override
  String get wardrobeAddBatchHint => 'Añade varias fotos a la vez';

  @override
  String get wardrobeAddCamera => 'Hacer foto';

  @override
  String get wardrobeAddChooseSource => '¿Cómo quieres añadirla?';

  @override
  String get wardrobeAddGallery => 'Elegir de la galería';

  @override
  String get wardrobeAddNoPhoto => 'Guardar sin foto';

  @override
  String get wardrobeAddNoPhotoHint => 'Puedes añadir una foto después';

  @override
  String get wardrobeAddNoPhotoSelected =>
      'Registro sin foto: se mostrará un icono de categoría.';

  @override
  String get wardrobeAddPrivacyNote =>
      'Las fotos se procesan y guardan en tu dispositivo; se elimina la ubicación y no se sube nada.';

  @override
  String get wardrobeArchive => 'Archivar';

  @override
  String get wardrobeArchived => 'Archivado';

  @override
  String get wardrobeArchivedNote =>
      'Esta prenda está archivada; no aparece en la lista ni en sugerencias.';

  @override
  String get wardrobeBatchCancelAll => 'Cancelar todas las restantes';

  @override
  String get wardrobeBatchCancelAllMessage =>
      'Se quitarán de la cola todas las fotos sin guardar. Las guardadas siguen en tu armario.';

  @override
  String get wardrobeBatchClearFinished => 'Quitar las terminadas de la lista';

  @override
  String get wardrobeBatchEmpty => 'No hay fotos en la cola';

  @override
  String get wardrobeBatchIntro =>
      'Elige varias fotos. Cada una será una prenda; puedes revisarla, editarla u omitirla antes de guardar.';

  @override
  String wardrobeBatchNeedsCategory(Object count) {
    return '$count prendas necesitan categoría.';
  }

  @override
  String get wardrobeBatchNoCategory => 'Sin categoría elegida';

  @override
  String get wardrobeBatchPick => 'Elegir fotos';

  @override
  String wardrobeBatchProgress(Object done, Object total) {
    return '$done / $total fotos procesadas';
  }

  @override
  String wardrobeBatchSaveReady(Object count) {
    return 'Guardar las listas ($count)';
  }

  @override
  String wardrobeBatchSaved(Object count, Object failed) {
    return '$count prendas guardadas, $failed fallidas.';
  }

  @override
  String get wardrobeBatchStatusDuplicate => 'Ya está en tu armario; omitida';

  @override
  String get wardrobeBatchStatusFailed => 'No se pudo procesar';

  @override
  String get wardrobeBatchStatusNeedsCategory => 'Elige una categoría';

  @override
  String get wardrobeBatchStatusPending => 'Procesando…';

  @override
  String get wardrobeBatchStatusReady => 'Lista para guardar';

  @override
  String get wardrobeBatchStatusSaved => 'Guardada';

  @override
  String get wardrobeBatchStatusSkipped => 'Omitida';

  @override
  String get wardrobeBgFailed =>
      'No se pudo quitar el fondo; se conserva la foto original.';

  @override
  String get wardrobeBgHint =>
      'Se hace en tu dispositivo; desactívalo para volver atrás.';

  @override
  String get wardrobeBgRemove => 'Quitar el fondo';

  @override
  String get wardrobeBgUnavailable => 'No disponible en este dispositivo.';

  @override
  String get wardrobeBgWorking => 'Quitando el fondo';

  @override
  String get wardrobeCareAllClean => 'Todo limpio';

  @override
  String get wardrobeCareAllToLaundry => 'Todo a lavar';

  @override
  String wardrobeCareBulkDone(Object count) {
    return '$count prendas actualizadas.';
  }

  @override
  String get wardrobeCareGroupEmpty => 'No hay prendas en este grupo.';

  @override
  String get wardrobeCareIntro =>
      'Sigue aquí las prendas sucias, en lavado o en arreglo. Solo las limpias se usan en sugerencias.';

  @override
  String get wardrobeCareNoEvents => 'Aún no hay actividad de cuidado.';

  @override
  String get wardrobeCareRecent => 'Actividad de cuidado reciente';

  @override
  String get wardrobeCategoryAll => 'Todo';

  @override
  String get wardrobeCategoryName => 'Nombre de la categoría';

  @override
  String get wardrobeCategoryNew => 'Nueva categoría';

  @override
  String get wardrobeCategorySlot => 'Lugar en el conjunto';

  @override
  String get wardrobeCategoryUnknown => 'Sin categoría';

  @override
  String wardrobeCount(Object count) {
    return '$count prendas';
  }

  @override
  String get wardrobeDefaultName => 'Mi armario principal';

  @override
  String get wardrobeDeleteMessage =>
      'La prenda y su foto se eliminarán de este dispositivo.';

  @override
  String wardrobeDeleteMessageUsed(Object count) {
    return 'Esta prenda se usa en $count conjuntos. El historial se conserva; allí aparecerá como «eliminada».';
  }

  @override
  String get wardrobeDeleteTitle => '¿Eliminar esta prenda?';

  @override
  String get wardrobeDeletedItem => 'Prenda eliminada';

  @override
  String get wardrobeDetailChangeStatus => 'Cambiar estado';

  @override
  String get wardrobeDetailCreateOutfit => 'Crear un conjunto con esta prenda';

  @override
  String get wardrobeDetailInfo => 'Información';

  @override
  String get wardrobeDetailNeverWorn => 'Aún no se ha registrado como usada.';

  @override
  String get wardrobeDetailSuggest => 'Sugerir conjuntos con esta prenda';

  @override
  String get wardrobeDetailWearCount => 'Veces usada';

  @override
  String get wardrobeDetailWearHistory => 'Historial de uso';

  @override
  String get wardrobeEmptyMessage =>
      'Tu armario está vacío. Tu ropa se guarda solo en este dispositivo.';

  @override
  String get wardrobeEmptyStep1 =>
      'Fotografía una prenda o elige una de la galería.';

  @override
  String get wardrobeEmptyStep2 =>
      'Elige su categoría; añade color, temporada y más si quieres.';

  @override
  String get wardrobeEmptyStep3 =>
      'Tras algunas prendas, crea conjuntos u obtén sugerencias.';

  @override
  String get wardrobeEmptyTitle => 'Empieza a crear tu armario';

  @override
  String get wardrobeFavoriteAdd => 'Añadir a favoritos';

  @override
  String get wardrobeFavoriteRemove => 'Quitar de favoritos';

  @override
  String get wardrobeFilterClearAll => 'Borrar filtros';

  @override
  String get wardrobeFilterColorFamily => 'Familia de color';

  @override
  String get wardrobeFilterFavoritesOnly => 'Solo favoritos';

  @override
  String get wardrobeFilterIncludeArchived => 'Incluir archivadas';

  @override
  String get wardrobeFilterSort => 'Ordenar por';

  @override
  String get wardrobeFormBrand => 'Marca';

  @override
  String get wardrobeFormCategory => 'Categoría';

  @override
  String get wardrobeFormCategoryRequired => 'Elige una categoría.';

  @override
  String get wardrobeFormColors => 'Colores';

  @override
  String get wardrobeFormCurrency => 'Moneda';

  @override
  String get wardrobeFormDetails => 'Detalles';

  @override
  String get wardrobeFormLocation => 'Ubicación (¿dónde en el armario?)';

  @override
  String get wardrobeFormLocationHint => 'p. ej. Balda superior';

  @override
  String get wardrobeFormName => 'Nombre';

  @override
  String get wardrobeFormNameHint => 'p. ej. Camisa de lino azul';

  @override
  String get wardrobeFormNote => 'Nota';

  @override
  String get wardrobeFormOccasions => 'Ocasión';

  @override
  String get wardrobeFormPattern => 'Estampado';

  @override
  String get wardrobeFormPrice => 'Precio de compra';

  @override
  String get wardrobeFormPriceInvalid =>
      'Introduce un importe válido (p. ej. 249,90).';

  @override
  String get wardrobeFormPurchaseDate => 'Fecha de compra';

  @override
  String get wardrobeFormPurchaseDateNone => 'Sin indicar';

  @override
  String get wardrobeFormSeasons => 'Temporada';

  @override
  String get wardrobeFormSeasonsHint =>
      'Si no eliges ninguna, se considera para todo el año.';

  @override
  String get wardrobeFormSize => 'Talla';

  @override
  String get wardrobeFormStatus => 'Estado';

  @override
  String get wardrobeFormSubcategory => 'Subcategoría';

  @override
  String get wardrobeFormType => 'Tipo';

  @override
  String get wardrobeMore => 'Más opciones';

  @override
  String get wardrobeNoMatchMessage =>
      'Prueba a cambiar la búsqueda o los filtros.';

  @override
  String get wardrobeNoMatchTitle => 'No hay prendas coincidentes';

  @override
  String get wardrobeNotFound => 'Prenda no encontrada';

  @override
  String get wardrobeNotFoundMessage =>
      'Esta prenda fue eliminada o no pertenece a esta cuenta.';

  @override
  String get wardrobePhotoCameraFailed =>
      'No se pudo abrir la cámara. Revisa el permiso en ajustes.';

  @override
  String get wardrobePhotoCrop => 'Recortar / girar';

  @override
  String get wardrobePhotoCropFailed => 'No se pudo abrir el recorte.';

  @override
  String get wardrobePhotoPickFailed =>
      'No se pudo seleccionar la foto. Inténtalo de nuevo.';

  @override
  String get wardrobePhotoPreview => 'Vista previa de la foto';

  @override
  String get wardrobePhotoProcessFailed =>
      'No se pudo procesar esta foto. Prueba con otra.';

  @override
  String get wardrobePhotoProcessing => 'Preparando la foto';

  @override
  String get wardrobePhotoRequired => 'Elige una foto o guarda sin foto.';

  @override
  String get wardrobeSearchHint => 'Busca nombre, marca o nota';

  @override
  String get wardrobeSelectorLabel => 'Selector de armario';

  @override
  String get wardrobeSortLeastWorn => 'Menos usadas';

  @override
  String get wardrobeSortMostWorn => 'Más usadas';

  @override
  String get wardrobeSortName => 'Por nombre';

  @override
  String get wardrobeSortNewest => 'Más recientes';

  @override
  String get wardrobeSortOldest => 'Más antiguas';

  @override
  String wardrobeStatusChanged(Object status) {
    return 'Estado: $status';
  }

  @override
  String get wardrobeStatusInvalid =>
      'Este cambio de estado no está permitido.';

  @override
  String wardrobeStatusMoveTo(Object status) {
    return 'Marcar como $status';
  }

  @override
  String get wardrobeSuggestCategory =>
      'Sugerencia de categoría (toca para confirmar):';

  @override
  String get wardrobeSuggestColors => 'Colores detectados en la foto:';

  @override
  String get wardrobeSuggestNone =>
      'No se pudo sugerir una categoría; elígela tú.';

  @override
  String get wardrobeTools => 'Herramientas del armario';

  @override
  String get wardrobeUnarchive => 'Desarchivar';

  @override
  String get settingsLanguageSystem => 'Idioma del dispositivo';
}
