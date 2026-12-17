// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get accAddToOutfit => 'Añadir al conjunto';

  @override
  String get accAdded => 'Accesorio añadido al conjunto';

  @override
  String get accColorCheck => 'Revisa la combinación de colores';

  @override
  String get accColorOk => 'Los colores combinan';

  @override
  String get accIdeaHair =>
      'Un peinado sencillo o recogido que vaya con el conjunto.';

  @override
  String get accIdeaMakeup =>
      'Un tono de labios u ojos cercano al color de acento.';

  @override
  String get accIdeaNails =>
      'Un esmalte que repita el color de acento o uno neutro.';

  @override
  String accIdeaWithColor(Object color) {
    return 'Una pieza en $color podría completar el conjunto.';
  }

  @override
  String get accIdeas => 'Ideas (no están en tu armario)';

  @override
  String get accIdeasNote => 'Son solo ideas, no recomendaciones de compra.';

  @override
  String get accIntro =>
      'Elige un conjunto para ver los accesorios de tu armario que combinan y, aparte, ideas que no tienes. Los accesorios son para todo el mundo.';

  @override
  String get accKindBag => 'Bolso';

  @override
  String get accKindBelt => 'Cinturón';

  @override
  String get accKindHair => 'Pelo';

  @override
  String get accKindJewelry => 'Joyas';

  @override
  String get accKindMakeup => 'Maquillaje';

  @override
  String get accKindNails => 'Uñas';

  @override
  String get accKindOther => 'Otro accesorio';

  @override
  String get accKindScarf => 'Pañuelo / bufanda';

  @override
  String get accKindTie => 'Corbata';

  @override
  String get accKindWatch => 'Reloj';

  @override
  String get accOwned => 'En tu armario';

  @override
  String get accOwnedNone => 'No hay accesorios limpios en tu armario.';

  @override
  String get accSuggestionBadge => 'Idea';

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
  String get analyzeAddToList => 'Añadir a la lista de compras';

  @override
  String get analyzeBudgetLimit => 'Tu límite de presupuesto';

  @override
  String get analyzeBudgetNoPrice =>
      'No has introducido precio, así que no se ha calculado el presupuesto. Los precios nunca se estiman.';

  @override
  String analyzeBudgetOver(Object over, Object total) {
    return 'Presupuesto superado: junto con tu lista el total es $total, $over por encima de tu límite.';
  }

  @override
  String analyzeBudgetProjected(Object total) {
    return 'Con esto, tu lista de compras abierta suma $total.';
  }

  @override
  String analyzeBudgetWithin(Object limit, Object total) {
    return 'Junto con tu lista el total es $total, dentro de tu límite de $limit.';
  }

  @override
  String get analyzeCategory => 'Categoría';

  @override
  String get analyzeColor => 'Color';

  @override
  String get analyzeColorNothingToCompare =>
      'No hay prendas limpias complementarias con color para comparar.';

  @override
  String analyzeColorResult(Object ok, Object total) {
    return 'Según las reglas de color, combina con $ok de $total prendas limpias complementarias.';
  }

  @override
  String get analyzeColorUnknown =>
      'No has elegido color, así que no se ha calculado la armonía de colores.';

  @override
  String analyzeDataUsed(Object count) {
    return 'Datos usados: categoría, color y temporada de las $count prendas limpias y activas de tu armario, más lo que has introducido. Las reglas son las mismas que las de las sugerencias de conjuntos.';
  }

  @override
  String get analyzeIntro =>
      'Describe la prenda que piensas comprar y descubre cómo combina con las prendas reales de tu armario. No damos una puntuación única, solo mostramos los componentes del cálculo.';

  @override
  String get analyzeKindNeed => 'Lo has marcado como necesidad.';

  @override
  String get analyzeKindWant => 'Lo has marcado como deseo; no hay prisa.';

  @override
  String get analyzeLink => 'Enlace del producto';

  @override
  String get analyzeLinkInvalid =>
      'Solo puedes introducir un enlace válido que empiece por https://.';

  @override
  String get analyzeLinkNote =>
      'El enlace solo se guarda como nota. Los detalles del producto, el precio y el stock no se obtienen ni se verifican desde el enlace: introduce los datos a mano.';

  @override
  String get analyzeNameRequired =>
      'Introduce un nombre para añadirlo a la lista.';

  @override
  String analyzeOutfits(Object count, Object seasons) {
    return 'Para $seasons, esta prenda permite $count nuevos conjuntos válidos.';
  }

  @override
  String analyzeOutfitsCapped(Object count, Object seasons) {
    return 'Para $seasons, esta prenda permite al menos $count nuevos conjuntos válidos (el recuento se detiene aquí).';
  }

  @override
  String get analyzePattern => 'Estampado';

  @override
  String get analyzePhotoAdd => 'Añadir foto (opcional)';

  @override
  String get analyzePhotoChange => 'Cambiar foto';

  @override
  String get analyzePhotoNote =>
      'La foto solo se usa en este dispositivo para sugerir colores y se elimina al salir del análisis. La categoría y el color no se detectan automáticamente: los eliges tú.';

  @override
  String get analyzePhotoSuggested =>
      'Colores sugeridos a partir de la foto (toca para confirmar):';

  @override
  String get analyzePickCategory =>
      'Elige primero una categoría para ver el análisis.';

  @override
  String get analyzePreview => 'Conjuntos de ejemplo con esta prenda';

  @override
  String analyzePreviewItem(Object n) {
    return 'Conjunto de ejemplo $n';
  }

  @override
  String get analyzePreviewNone =>
      'Ahora mismo no se puede crear un conjunto válido con esta prenda:';

  @override
  String get analyzeResults => 'Compatibilidad con el armario';

  @override
  String get analyzeSeasons => 'Temporadas';

  @override
  String analyzeSimilar(Object count) {
    return 'Prendas similares ($count)';
  }

  @override
  String get analyzeSimilarNote =>
      'La similitud es una sugerencia basada en categoría, color y estampado; no significa que las prendas sean idénticas.';

  @override
  String analyzeSlotCount(Object count, Object slot) {
    return 'Ya tienes $count prendas de tipo $slot para estas temporadas.';
  }

  @override
  String analyzeSlotGap(Object slot) {
    return 'No tienes prendas de tipo $slot para estas temporadas; esta prenda cubre un hueco.';
  }

  @override
  String get analyzeUpdateItem => 'Actualizar el artículo de la lista';

  @override
  String get appCompany => 'Magic Lumos Software';

  @override
  String get appName => 'ClosetNexa';

  @override
  String get appNameShort => 'ClosetNexa';

  @override
  String get appSlogan => 'Tu armario. Tu estilo. Tu mundo.';

  @override
  String get archiveAdd => 'Archivar prendas';

  @override
  String archiveDone(Object count) {
    return '$count prendas archivadas.';
  }

  @override
  String get archiveEmpty => 'No hay prendas archivadas.';

  @override
  String get archiveIntro =>
      'Archiva la ropa fuera de temporada o que no usas ahora. No se elimina: tus conjuntos anteriores se conservan y quedan fuera de las sugerencias y estadísticas activas.';

  @override
  String get archiveNote =>
      'Las prendas sin temporada cuentan para todo el año y no entran en la sugerencia de temporada.';

  @override
  String get archiveReason => 'Motivo de archivo';

  @override
  String get archiveReasonDisposal => 'Donada / vendida';

  @override
  String get archiveReasonInactive => 'Inactiva (sin usar por ahora)';

  @override
  String get archiveReasonOther => 'Otro';

  @override
  String get archiveReasonSeason => 'Fuera de temporada';

  @override
  String get archiveRestore => 'Restaurar';

  @override
  String archiveRestored(Object count) {
    return '$count prendas restauradas.';
  }

  @override
  String archiveSeasonBody(Object count) {
    return '$count prendas no están marcadas para esta temporada. Si quieres, puedes revisarlas y archivarlas.';
  }

  @override
  String get archiveSeasonNone => 'No hay prendas marcadas fuera de temporada.';

  @override
  String get archiveSeasonReview => 'Revisar';

  @override
  String archiveSeasonTitle(Object season) {
    return 'Archivo de temporada ($season)';
  }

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
  String get calendarReminderTime => 'Hora del recordatorio';

  @override
  String get calendarReminderTitle => 'Conjunto de hoy';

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
  String capsuleColors(Object count) {
    return 'Variedad de familias de color: $count';
  }

  @override
  String get capsuleDeleteBody =>
      'La cápsula se elimina; su ropa sigue en tu armario.';

  @override
  String get capsuleEmpty => 'Aún no hay cápsulas.';

  @override
  String get capsuleIntro =>
      'Crea una cápsula con pocas prendas; la app cuenta los conjuntos válidos reales que puedes formar.';

  @override
  String capsuleMissing(Object list) {
    return 'Falta: $list';
  }

  @override
  String get capsuleName => 'Nombre de la cápsula';

  @override
  String get capsuleNameHint => 'p. ej. Oficina otoño';

  @override
  String get capsuleNew => 'Nueva cápsula';

  @override
  String get capsuleNoPieces => 'Aún no hay prendas seleccionadas.';

  @override
  String capsuleOutfits(Object count) {
    return '$count conjuntos válidos';
  }

  @override
  String capsuleOutfitsCapped(Object count) {
    return 'Al menos $count conjuntos válidos';
  }

  @override
  String capsulePerPiece(Object value) {
    return 'Conjuntos por prenda: $value';
  }

  @override
  String get capsulePick => 'Elige las prendas de la cápsula';

  @override
  String capsulePieces(Object count) {
    return 'Prendas ($count)';
  }

  @override
  String get capsuleRuleNote =>
      'El recuento sigue la misma regla que las sugerencias: (parte de arriba + abajo o pieza única) + zapatos con colores que combinan. El estado limpio/sucio no cuenta al planificar.';

  @override
  String capsuleSeasons(Object list) {
    return 'Temporadas con conjuntos válidos: $list';
  }

  @override
  String capsuleSummary(Object outfits, Object pieces, Object target) {
    return '$pieces prendas · $outfits conjuntos · objetivo $target';
  }

  @override
  String get capsuleTarget => 'Número objetivo de conjuntos';

  @override
  String capsuleTargetMet(Object target) {
    return 'Objetivo de $target conjuntos alcanzado.';
  }

  @override
  String capsuleTargetMissing(Object left, Object target) {
    return 'Objetivo $target; faltan $left conjuntos.';
  }

  @override
  String get care2ActionDone => 'Limpio';

  @override
  String get care2ActionDryClean => 'A la tintorería';

  @override
  String get care2ActionIron => 'Planchado';

  @override
  String get care2ActionRepair => 'Enviar a arreglar';

  @override
  String get care2ActionRepaired => 'Vuelve del arreglo';

  @override
  String get care2ActionWash => 'A lavar';

  @override
  String get care2Applied => 'Cuidado registrado.';

  @override
  String get care2GroupBleach => 'Lejía';

  @override
  String get care2GroupDry => 'Secado';

  @override
  String get care2GroupIron => 'Planchado';

  @override
  String get care2GroupPro => 'Limpieza profesional';

  @override
  String get care2GroupWash => 'Lavado';

  @override
  String get care2Intro =>
      'Registra lavados, limpieza en seco, planchado y arreglos. Los estados siguen las mismas reglas que el cuidado básico.';

  @override
  String get care2Label => 'Etiqueta de cuidado';

  @override
  String get care2LabelNote =>
      'Las etiquetas no se leen automáticamente; elige los símbolos tal como aparecen. Las instrucciones del fabricante siempre tienen prioridad.';

  @override
  String get care2NoLabel => 'Sin etiqueta de cuidado';

  @override
  String get care2NotAllowed =>
      'Esta acción no es posible en el estado actual de la prenda.';

  @override
  String get care2Note => 'Nota de cuidado';

  @override
  String get care2NoteHelp =>
      'Puedes añadir aquí cualquier instrucción extra de la etiqueta.';

  @override
  String get care2SymbolBleachOk => 'Admite lejía';

  @override
  String get care2SymbolDryClean => 'Limpieza en seco';

  @override
  String get care2SymbolFlatDry => 'Secar en horizontal';

  @override
  String get care2SymbolHandWash => 'Lavar a mano';

  @override
  String get care2SymbolIronHigh => 'Planchar a alta temperatura';

  @override
  String get care2SymbolIronLow => 'Planchar a baja temperatura';

  @override
  String get care2SymbolIronMedium => 'Planchar a temperatura media';

  @override
  String get care2SymbolLineDry => 'Secar colgado';

  @override
  String get care2SymbolNoBleach => 'No usar lejía';

  @override
  String get care2SymbolNoDryClean => 'No limpiar en seco';

  @override
  String get care2SymbolNoIron => 'No planchar';

  @override
  String get care2SymbolNoTumble => 'No usar secadora';

  @override
  String get care2SymbolNoWash => 'No lavar';

  @override
  String get care2SymbolTumbleLow => 'Secadora a baja temperatura';

  @override
  String get care2SymbolTumbleNormal => 'Secadora';

  @override
  String get care2SymbolWash30 => 'Lavar a 30 °C';

  @override
  String get care2SymbolWash40 => 'Lavar a 40 °C';

  @override
  String get care2SymbolWash60 => 'Lavar a 60 °C';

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
  String get challengeAbandon => 'Abandonar';

  @override
  String get challengeActive => 'Retos en curso';

  @override
  String get challengeAvailable => 'Empezar un reto';

  @override
  String get challengeFewPiecesDesc =>
      'Elige de 3 a 10 prendas; durante 5 de los próximos 7 días, usa solo esas.';

  @override
  String get challengeFewPiecesMin => 'Elige al menos 3 prendas.';

  @override
  String get challengeFewPiecesPick => 'Elige de 3 a 10 prendas';

  @override
  String get challengeFewPiecesTitle => 'Una semana con pocas prendas';

  @override
  String get challengeForgottenDesc =>
      'En 14 días, ponte una prenda que no usas desde hace 90 días.';

  @override
  String get challengeForgottenNone =>
      'No hay prendas sin usar desde hace 90 días; este reto no hace falta ahora.';

  @override
  String get challengeForgottenTitle => 'Prenda olvidada';

  @override
  String get challengeHistory => 'Retos anteriores';

  @override
  String get challengeIntro =>
      'Retos opcionales para redescubrir lo que ya tienes. El progreso sale solo de los registros reales de uso; ningún reto exige comprar.';

  @override
  String get challengeNoShoppingDesc =>
      'Siete días sin registrar compras de ropa. Una prenda con fecha de compra o un artículo de la lista marcado como «comprado» termina el reto.';

  @override
  String get challengeNoShoppingTitle => 'Semana sin compras';

  @override
  String get challengeNote =>
      'El progreso se actualiza cuando confirmas un conjunto como usado en el calendario o registras un uso.';

  @override
  String challengeProgress(Object progress, Object target) {
    return 'Progreso: $progress/$target';
  }

  @override
  String get challengeSevenDaysDesc =>
      'En 14 días, ponte un conjunto distinto en 7 días diferentes.';

  @override
  String get challengeSevenDaysTitle => '7 días distintos';

  @override
  String get challengeStart => 'Empezar';

  @override
  String get challengeStarted => 'Reto iniciado.';

  @override
  String get challengeStateAbandoned => 'Abandonado';

  @override
  String get challengeStateActive => 'En curso';

  @override
  String get challengeStateCompleted => 'Completado';

  @override
  String get challengeStateExpired => 'Tiempo agotado';

  @override
  String get challengeStateFailed => 'No completado';

  @override
  String get chatBubbleLocal => 'Sugerencia local';

  @override
  String get chatClearBody =>
      'Todo el historial de chat de este dispositivo se borra de forma permanente.';

  @override
  String get chatClearConfirm => 'Borrar';

  @override
  String get chatClearTitle => 'Borrar chat';

  @override
  String get chatConsentNotSent =>
      'No se envía: fotos, notas, precios, ubicación.';

  @override
  String get chatConsentSent =>
      'Se envía: tu petición y el ID, categoría, color, temporada, estampado y material de tu ropa.';

  @override
  String get chatConsentTitle => 'Permitir el asistente de estilo con IA';

  @override
  String get chatConsentTraining =>
      'Tus datos no se usan para entrenar modelos ni para analítica.';

  @override
  String get chatConsentVoice =>
      'En las peticiones de voz solo se envía el texto que confirmas; no se envía audio.';

  @override
  String chatDropped(Object n) {
    return 'Se ocultaron $n prendas sugeridas que no están en tu armario.';
  }

  @override
  String get chatFallbackInvalid =>
      'La IA no pudo dar una respuesta válida; no se usó cupo. Abajo tienes sugerencias del motor del dispositivo.';

  @override
  String get chatFallbackNoConsent =>
      'El permiso de IA está desactivado. Se usó el motor del dispositivo; no se envió nada.';

  @override
  String get chatFallbackNotConfigured =>
      'El asistente de estilo con IA no está configurado en el servidor en esta versión. Se usó el motor del dispositivo.';

  @override
  String get chatFallbackOffline =>
      'Sin conexión. Se usó el motor del dispositivo.';

  @override
  String get chatFallbackQuota =>
      'Tu cupo de IA se agotó. Hasta que se renueve se usa el motor del dispositivo.';

  @override
  String get chatFallbackRate =>
      'Demasiadas peticiones; inténtalo en un momento. De momento, sugerencias locales:';

  @override
  String get chatFallbackSignedOut =>
      'Para el asistente de IA debes iniciar sesión. Se usó el motor del dispositivo.';

  @override
  String get chatFallbackUnavailable =>
      'La IA no está disponible temporalmente. Se usó el motor del dispositivo.';

  @override
  String get chatHint =>
      'Ej. ¿qué me pongo mañana para clase con mi pantalón negro?';

  @override
  String get chatListening =>
      'Escuchando… puedes editar el texto antes de enviarlo';

  @override
  String get chatLocalEmpty =>
      'No hay suficientes prendas limpias en tu armario para una sugerencia.';

  @override
  String get chatLocalMore => 'Abrir en sugerencias avanzadas';

  @override
  String get chatLocalNote =>
      'La IA solo puede sugerir prendas reales de tu armario. Lo que no tienes se muestra aparte como \"no está en tu armario\".';

  @override
  String get chatLocalTitle => 'Del motor del dispositivo';

  @override
  String get chatMicStart => 'Petición de voz';

  @override
  String get chatMicStop => 'Dejar de escuchar';

  @override
  String get chatMicUnavailable =>
      'Permiso de micrófono denegado o reconocimiento de voz no disponible. Puedes seguir escribiendo.';

  @override
  String get chatMissingBadge => 'No lo tienes';

  @override
  String get chatMissingNote => 'Son solo ideas; no están en tu armario.';

  @override
  String get chatMissingTitle => 'Ideas que no están en tu armario';

  @override
  String chatOutfit(Object n) {
    return 'Conjunto $n';
  }

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatSignIn =>
      'El asistente de estilo con IA necesita una cuenta. Sin iniciar sesión puedes usar el motor del dispositivo.';

  @override
  String get cloudErrorAlreadyMember => 'Ya eres miembro de esta familia.';

  @override
  String get cloudErrorFamilyFull =>
      'Este grupo está completo; no se pueden añadir más miembros.';

  @override
  String get cloudErrorGeneric =>
      'Algo salió mal. Inténtalo de nuevo más tarde.';

  @override
  String get cloudErrorInvitationExpired =>
      'La invitación ha caducado. Pide una nueva.';

  @override
  String get cloudErrorInvitationInvalid =>
      'La invitación no es válida o fue revocada.';

  @override
  String get cloudErrorNotAllowed => 'No tienes permiso para hacer esto.';

  @override
  String get cloudErrorNotConfigured =>
      'Este servicio en la nube no está disponible: aún no está configurado en el servidor.';

  @override
  String get cloudErrorOffline =>
      'No se pudo conectar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get cloudErrorQuota =>
      'Se alcanzó el límite de uso. Inténtalo más tarde.';

  @override
  String get cloudErrorSignIn =>
      'Para esto debes iniciar sesión con tu cuenta.';

  @override
  String get cloudErrorTooManyFamilies => 'Puedes crear como máximo 3 grupos.';

  @override
  String get cloudErrorTransferFirst =>
      'Transfiere la propiedad a otro miembro antes de salir.';

  @override
  String get cloudNeedAccount =>
      'Inicia sesión con tu cuenta para usar esto. Como invitado, tus datos solo se quedan en este dispositivo.';

  @override
  String get cloudUnavailableTitle => 'No disponible por ahora';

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
  String get coloranAddManual => 'Elegir colores';

  @override
  String get coloranAdded => 'Añadido a la paleta.';

  @override
  String get coloranAlready => 'Este color ya está en tu paleta.';

  @override
  String get coloranDecodeFailed => 'No se pudo abrir la foto.';

  @override
  String get coloranIntro =>
      'Crea una paleta personal con los colores que te gustan. Se usa como colores favoritos en sugerencias y análisis.';

  @override
  String coloranNearest(Object name) {
    return 'Color más cercano: $name';
  }

  @override
  String get coloranNoInference =>
      'La foto es opcional, se procesa solo en tu dispositivo y no se guarda. La app no saca conclusiones sobre tu cara, tu piel ni tu origen; la paleta la decides tú.';

  @override
  String get coloranPalette => 'Mi paleta';

  @override
  String get coloranPaletteEmpty =>
      'Tu paleta está vacía. Añade colores abajo.';

  @override
  String get coloranPhoto => 'Tomar un color de una foto (opcional)';

  @override
  String get coloranPhotoHelp =>
      'Elige una foto y toca el punto cuyo color quieres, por ejemplo una tela que te guste.';

  @override
  String get coloranPick => 'Elegir foto';

  @override
  String get coloranPickOther => 'Elegir otra foto';

  @override
  String get coloranTapHint => 'Toca la foto para tomar un color.';

  @override
  String get coloranUncertain =>
      'La muestra puede ser irregular o la luz escasa/excesiva; revisa el resultado.';

  @override
  String get coloranUncertainty =>
      'Según la luz, la cámara y el balance de blancos, un color puede verse distinto en una foto; la muestra es solo una sugerencia.';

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
  String get commonPremiumBadge => 'Premium';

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
  String get commonUnavailableShort => 'No disponible';

  @override
  String get commonUndo => 'Deshacer';

  @override
  String get commonUnknown => 'Desconocido';

  @override
  String get commonYes => 'Sí';

  @override
  String get consentOff => 'Desactivado — no se envía nada';

  @override
  String get consentOn => 'Activado';

  @override
  String get consentRevokeNote =>
      'Puedes desactivarlo cuando quieras; después no se inicia ninguna petición nueva.';

  @override
  String get consentSignInAction => 'Iniciar sesión';

  @override
  String get consentSignInTitle => 'Cuenta necesaria';

  @override
  String get coupleCreate => 'Crear grupo de pareja';

  @override
  String get coupleCreated =>
      'Grupo de pareja creado. Ahora invita a tu pareja.';

  @override
  String get coupleIntro =>
      'Dos adultos pueden ver conjuntos combinados en color y estilo compartiendo las prendas que elijan. Cada uno debe dar su consentimiento por separado.';

  @override
  String get coupleInviteAction => 'Invitar a tu pareja';

  @override
  String get coupleInviteTitle => 'Invitación de pareja';

  @override
  String get coupleLeave => 'Salir del grupo de pareja';

  @override
  String get coupleLeaveBody =>
      'Si sales, se cierra de inmediato lo compartido y se eliminan tus prendas compartidas.';

  @override
  String get coupleMyConsent => 'Acepto compartir en pareja';

  @override
  String get coupleMyConsentHelp =>
      'Si retiras tu consentimiento, se cierra lo compartido y se eliminan tus prendas compartidas.';

  @override
  String get coupleNoteAdults =>
      'Compartir en pareja es solo para dos adultos.';

  @override
  String get coupleNoteRevoke =>
      'El acceso se cierra de inmediato cuando uno de los dos retira el consentimiento o sale.';

  @override
  String couplePairMine(Object items) {
    return 'Tú: $items';
  }

  @override
  String couplePairPartner(Object items) {
    return 'Tu pareja: $items';
  }

  @override
  String get couplePartnerConsentNo =>
      'Tu pareja aún no ha dado su consentimiento.';

  @override
  String get couplePartnerConsentYes => 'Tu pareja ha dado su consentimiento.';

  @override
  String couplePartnerShared(Object n) {
    return 'Prendas compartidas por tu pareja: $n';
  }

  @override
  String get coupleShareEmpty => 'No hay prendas en tu armario para compartir.';

  @override
  String get coupleShareTitle => 'Prendas que compartes';

  @override
  String get coupleShareWhat =>
      'Solo se comparten nombre, tipo, color, temporada y ocasión. No se comparten fotos, precios, marcas ni notas.';

  @override
  String get coupleStatusClosed =>
      'Lo compartido está cerrado: se necesitan ambos consentimientos.';

  @override
  String get coupleStatusOpen => 'Compartir activo';

  @override
  String get coupleSuggestAction => 'Sugerir conjuntos combinados';

  @override
  String get coupleSuggestNone =>
      'Ahora no se puede formar ningún par de conjuntos combinados válido con las prendas compartidas.';

  @override
  String get coupleSuggestTitle => 'Conjuntos que combinan juntos';

  @override
  String get coupleUnnamed => 'Prenda sin nombre';

  @override
  String get coupleWaitingPartner => 'Esperando a que tu pareja se una';

  @override
  String get dailyAlternatives => 'Alternativas';

  @override
  String get dailyAlternativesNote =>
      'Si eliges una alternativa, se te preguntará antes de sustituir el plan actual.';

  @override
  String get dailyDirtyMessage =>
      'Las prendas elegidas se marcan como sucias y no se sugerirán hasta que estén limpias. Puedes no elegir ninguna.';

  @override
  String get dailyDirtyTitle => '¿Qué prendas hay que lavar?';

  @override
  String get dailyNoPlan =>
      'No hay plan para este día; puedes planificar una de las sugerencias de abajo.';

  @override
  String get dailyNotifBody =>
      'Echa un vistazo al plan y a las sugerencias de hoy.';

  @override
  String get dailyNotifTitle => '¿Qué me pongo hoy?';

  @override
  String get dailyOpenDay => 'Abrir día';

  @override
  String get dailyPlan => 'Plan del día';

  @override
  String get dailyReminder => 'Recordatorio matinal';

  @override
  String dailyReminderAt(Object time) {
    return 'Hacia las $time';
  }

  @override
  String get dailyReminderDenied =>
      'Las notificaciones no están permitidas; puedes seguir viendo las sugerencias en la app.';

  @override
  String get dailyReminderNote =>
      'El recordatorio se vuelve a programar para la mañana siguiente cada vez que abres la app. Puede llegar unos minutos tarde por límites de batería y del sistema.';

  @override
  String get dailyReminderOff => 'Desactivado';

  @override
  String get dailyReminderSet => 'Recordatorio matinal activado';

  @override
  String get dailyReminderTime => 'Hora del recordatorio';

  @override
  String get dailyReminderToggle => 'Recordármelo cada mañana';

  @override
  String get dailyShowAlternatives => 'Ver alternativas';

  @override
  String get dailySuggestions => 'Sugerencias';

  @override
  String get dailyTomorrow => 'Mañana';

  @override
  String get dailyWeatherConcern =>
      'Puede que este plan no sea ideal para el tiempo indicado. No ha cambiado nada; mira alternativas si quieres.';

  @override
  String get disposalAdd => 'Añadir a una lista';

  @override
  String get disposalDoneBody =>
      'La prenda se archiva como «donada / vendida». Se conservan tus conjuntos y estadísticas anteriores.';

  @override
  String get disposalDoneRepairBody =>
      'La prenda se marca como de vuelta del arreglo y pasa a limpia.';

  @override
  String get disposalEmpty => 'Tus listas están vacías.';

  @override
  String get disposalHistory => 'Historial';

  @override
  String get disposalHistoryEmpty => 'Aún no hay registros.';

  @override
  String get disposalKindDiscard => 'Reciclar / desechar';

  @override
  String get disposalKindDonate => 'Donar';

  @override
  String get disposalKindRepair => 'Arreglar';

  @override
  String get disposalKindSell => 'Vender';

  @override
  String get disposalListed => 'Añadido a la lista.';

  @override
  String get disposalLists => 'Listas para donar / vender / arreglar';

  @override
  String get disposalMarkDone => 'Marcar como hecho';

  @override
  String get disposalNoPlatform =>
      'No hay integración con plataformas de venta, pagos ni envíos; las listas son solo para tu seguimiento.';

  @override
  String get disposalStatusCancelled => 'Cancelado';

  @override
  String get disposalStatusDone => 'Hecho';

  @override
  String get disposalStatusListed => 'En la lista';

  @override
  String get eventsAnniversary => 'Aniversario';

  @override
  String get eventsAnniversaryHint =>
      'Elegante y personal; primero tus prendas favoritas.';

  @override
  String get eventsBirthday => 'Cumpleaños';

  @override
  String get eventsBirthdayHint =>
      'Informal pero cuidado; un buen día para el color.';

  @override
  String get eventsDressActive => 'Activo';

  @override
  String get eventsDressCasual => 'Informal';

  @override
  String get eventsDressFormal => 'Formal';

  @override
  String get eventsDressSmart => 'Elegante';

  @override
  String get eventsEngagement => 'Pedida de mano';

  @override
  String get eventsEngagementHint =>
      'Un código formal parecido a una boda; prendas cuidadas y elegantes.';

  @override
  String get eventsGraduation => 'Graduación';

  @override
  String get eventsGraduationHint =>
      'Elegante pero cómodo; cuida el calzado, estarás mucho de pie.';

  @override
  String get eventsIntro =>
      'Elige una ocasión y se te sugerirán conjuntos de tu armario adecuados a su código de vestimenta. Primero eliges la fecha.';

  @override
  String get eventsJobInterview => 'Entrevista de trabajo';

  @override
  String get eventsJobInterviewHint =>
      'Sencillo y elegante; primero camisas, pantalones y blazers.';

  @override
  String get eventsNote =>
      'Los códigos de vestimenta son pautas generales; lo que pida el anfitrión siempre va primero.';

  @override
  String get eventsPickDate => 'Fecha del evento';

  @override
  String get eventsSchoolWork => 'Clase / trabajo';

  @override
  String get eventsSchoolWorkHint =>
      'Arreglado y cómodo; primero las prendas marcadas para el trabajo.';

  @override
  String get eventsTitle => 'Ocasión especial';

  @override
  String get eventsWedding => 'Boda';

  @override
  String get eventsWeddingHint =>
      'Primero prendas formales; se excluyen zapatillas, pantalones cortos y camisetas.';

  @override
  String familyCardTitle(Object n) {
    return 'Armario familiar · $n miembros';
  }

  @override
  String get familyChildren =>
      'Los perfiles infantiles no están disponibles en esta versión. Compartir en redes, fotos corporales y prueba virtual nunca se activan para niños.';

  @override
  String get familyCreate => 'Crear grupo familiar';

  @override
  String get familyCreated => 'Grupo familiar creado.';

  @override
  String get familyEmpty => 'Aún no estás en ningún grupo familiar.';

  @override
  String get familyInviteAction => 'Invitar a un miembro';

  @override
  String get familyInviteBody =>
      'Comparte este enlace solo con la persona que quieres invitar. Es válido 7 días y se puede usar una vez.';

  @override
  String get familyInviteCopy => 'Copiar';

  @override
  String familyInviteExpires(Object time) {
    return 'Caduca: $time';
  }

  @override
  String get familyInviteRevoke => 'Revocar invitación';

  @override
  String get familyInviteRevoked => 'Invitación revocada.';

  @override
  String get familyInviteShare => 'Compartir';

  @override
  String familyInviteShareText(Object link) {
    return 'Mi invitación a ClosetNexa: $link';
  }

  @override
  String get familyInviteTitle => 'Enlace de invitación';

  @override
  String get familyInviteViewer => 'Invitar a un observador';

  @override
  String get familyJoinAction => 'Unirme';

  @override
  String get familyJoinField => 'Enlace o código de invitación';

  @override
  String get familyJoinHint => 'Pega el enlace que te enviaron';

  @override
  String get familyJoinTitle => 'Unirse con una invitación';

  @override
  String get familyJoined => 'Te uniste al grupo.';

  @override
  String get familyLabelTitle => 'Nombre que se muestra en este dispositivo';

  @override
  String get familyLeave => 'Salir del grupo';

  @override
  String get familyLeaveBody =>
      'Si sales, las prendas que compartiste se quitan del grupo. Tu armario sigue siendo tuyo.';

  @override
  String get familyLeaveDeleteBody =>
      'Eres el único miembro; si sales, el grupo y lo compartido se eliminan.';

  @override
  String get familyLeft => 'Saliste del grupo.';

  @override
  String familyMemberAnon(Object id) {
    return 'Miembro $id';
  }

  @override
  String familyMyRole(Object role) {
    return 'Tu rol: $role';
  }

  @override
  String get familyNoContacts =>
      'Nunca se accede a tus contactos; las invitaciones solo funcionan con un enlace que compartes tú.';

  @override
  String get familyOwnership =>
      'Cada miembro es dueño de su armario. Solo se comparten las prendas que eliges; lo compartido se elimina cuando se retira el acceso.';

  @override
  String get familyRemoveAction => 'Quitar del grupo';

  @override
  String get familyRemoveBody =>
      'Este miembro pierde el acceso y las prendas que compartió se quitan del grupo.';

  @override
  String get familyRemoveTitle => '¿Quitar al miembro?';

  @override
  String get familyRemoved => 'Miembro quitado.';

  @override
  String get familyRoleAdmin => 'Administrador';

  @override
  String get familyRoleMember => 'Miembro';

  @override
  String get familyRoleOwner => 'Propietario';

  @override
  String get familyRoleViewer => 'Observador';

  @override
  String get familyTransferAction => 'Transferir propiedad';

  @override
  String get familyTransferBody =>
      'Este miembro pasa a ser propietario del grupo; tú pasas a ser administrador.';

  @override
  String get familyTransferTitle => '¿Transferir la propiedad?';

  @override
  String get familyYou => 'Tú';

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
  String get featureShoppingAdd => 'Añadir a la lista';

  @override
  String get featureShoppingAnalyze => 'Analizar antes de comprar';

  @override
  String get featureShoppingAnalyzeDesc =>
      'Descubre cuántos conjuntos crearía una prenda con tu armario antes de comprar.';

  @override
  String get featureShoppingDesc => 'Planifica necesidades y deseos.';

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
  String get featureStyleWorldDesc =>
      'Comparte conjuntos, inspírate y recrea looks con tu armario.';

  @override
  String get featureStyleWorldFollowing => 'Siguiendo';

  @override
  String get featureStyleWorldFollowingDesc =>
      'Publicaciones de quienes sigues.';

  @override
  String get featureStyleWorldGlobal => 'Ajustes de exploración global';

  @override
  String get featureStyleWorldGlobalDesc =>
      'Elige tendencias locales o globales por país, temporada y moneda.';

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
  String get garment2Location => 'Ubicación (armario/casa/trastero)';

  @override
  String get garment2Material => 'Material';

  @override
  String get garment2MaterialHint => 'p. ej. algodón, lana, lino';

  @override
  String get garment2SizeSystem => 'Sistema de tallas (opcional)';

  @override
  String get healthCOutfits => 'Potencial de conjuntos';

  @override
  String get healthCUnique => 'Singularidad';

  @override
  String get healthCUsage => 'Uso';

  @override
  String get healthCVariety => 'Variedad';

  @override
  String healthDOutfits(Object count, Object full) {
    return '$count conjuntos válidos ($full o más = puntuación máxima)';
  }

  @override
  String healthDUnique(Object dupes) {
    return '$dupes prendas casi idénticas (mismo tipo, color y estampado)';
  }

  @override
  String healthDUsage(Object active, Object worn) {
    return '$worn de $active prendas activas usadas en los últimos 90 días.';
  }

  @override
  String healthDUsageInsufficient(
    Object days,
    Object minDays,
    Object minWears,
    Object wears,
  ) {
    return 'Datos insuficientes: $days días de historial, $wears registros (se necesitan al menos $minDays días y $minWears registros).';
  }

  @override
  String healthDVariety(Object families, Object slots) {
    return 'Huecos básicos: $slots/4 · familias de color: $families';
  }

  @override
  String get healthFormula =>
      'Fórmula: 100 × (0,40 Uso + 0,20 Variedad + 0,25 Conjuntos + 0,15 Singularidad). Los componentes sin datos suficientes se excluyen y los pesos se reescalan.';

  @override
  String healthNotEnough(Object count, Object min) {
    return 'Se necesitan al menos $min prendas activas para la puntuación (ahora $count).';
  }

  @override
  String get healthNotPerson =>
      'Esta puntuación solo mide lo funcional que es tu armario; nunca te valora a ti, tu cuerpo ni tu aspecto.';

  @override
  String get healthPartial =>
      'Los datos de uso no bastan; la puntuación usa los demás componentes.';

  @override
  String healthScoreLabel(Object score) {
    return 'Puntuación de salud $score de 100';
  }

  @override
  String get healthTitle => 'Puntuación de salud del armario';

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
  String importApply(Object count) {
    return 'Importar $count registros';
  }

  @override
  String importDone(Object count) {
    return 'Importación completada: $count registros añadidos.';
  }

  @override
  String get importErrorFormat =>
      'Este archivo no tiene el formato de exportación de la app.';

  @override
  String get importErrorNewer =>
      'El archivo es de una versión más reciente de la app. Actualiza la app primero.';

  @override
  String get importErrorNotJson => 'El archivo no es un JSON válido.';

  @override
  String get importErrorRead => 'No se pudo leer el archivo.';

  @override
  String get importIntro =>
      'Importa un archivo de exportación (JSON) creado con esta app. Los registros que ya existen no se añaden dos veces.';

  @override
  String get importInvalid => 'No se puede importar este archivo';

  @override
  String importMissingPhotos(Object count) {
    return 'No se encontraron $count fotos en este dispositivo; esas prendas se añaden sin foto.';
  }

  @override
  String get importNothing => 'No hay registros nuevos';

  @override
  String get importOnDevice => 'Exportaciones en este dispositivo';

  @override
  String get importPhotosNote =>
      'Las fotos no van incluidas en el archivo. Si una foto no está en este dispositivo, la prenda se añade sin foto. Los recordatorios no se recrean; no se importa desde otras apps ni webs.';

  @override
  String get importPickFile => 'Elegir archivo';

  @override
  String importPreview(Object source) {
    return 'Vista previa: $source';
  }

  @override
  String get importRemindersNote =>
      'Los recordatorios no se importan; vuelve a crearlos en el calendario si los necesitas.';

  @override
  String importSkipped(Object count) {
    return '$count registros ya existían y se omitieron.';
  }

  @override
  String get importTGarments => 'Prendas';

  @override
  String get importTLocations => 'Ubicaciones';

  @override
  String get importTOther => 'Otros registros';

  @override
  String get importTOutfits => 'Conjuntos';

  @override
  String get importTPlans => 'Planes del calendario';

  @override
  String get importTShopping => 'Artículos de compra';

  @override
  String get importTWears => 'Registros de uso';

  @override
  String get inspoAddPiece => 'Añadir prenda';

  @override
  String get inspoCategoryOnly =>
      'Coincide solo por categoría porque no se indicó color.';

  @override
  String get inspoConfirmPiece => 'Confirmar prenda';

  @override
  String get inspoDoIHave => '¿Tengo este look en mi armario?';

  @override
  String get inspoEdit => 'Editar inspiración';

  @override
  String get inspoEmptyBody =>
      'Añade una foto o captura de un look que te guste y marca sus prendas; comprobaremos si tienes algunas parecidas en tu armario.';

  @override
  String get inspoEmptyError =>
      'Añade una foto, una nota o al menos una prenda.';

  @override
  String get inspoEmptyTitle => 'Tu tablero de inspiración está vacío';

  @override
  String inspoHaveCount(Object have, Object total) {
    return 'Similares a $have de $total prendas';
  }

  @override
  String get inspoLink => 'Enlace de origen';

  @override
  String inspoMissing(Object count) {
    return 'Prendas que faltan ($count)';
  }

  @override
  String get inspoMissingToShopping =>
      'Añadir las prendas que faltan a la lista de deseos';

  @override
  String get inspoNew => 'Añadir inspiración';

  @override
  String get inspoNoPieces => 'No hay prendas marcadas';

  @override
  String get inspoNoPiecesHelp =>
      'Marca primero las prendas de la imagen para comparar.';

  @override
  String get inspoNotFound =>
      'No se ha encontrado esta inspiración o se ha eliminado.';

  @override
  String get inspoNote => 'Nota';

  @override
  String get inspoPhotoAdd => 'Añadir foto o captura de pantalla';

  @override
  String get inspoPhotoChange => 'Cambiar foto';

  @override
  String get inspoPhotoNote =>
      'La foto solo se guarda en este dispositivo. Guarda imágenes de otras personas solo como inspiración personal.';

  @override
  String get inspoPieces => 'Prendas de la imagen';

  @override
  String get inspoPiecesNote =>
      'La app no reconoce prendas automáticamente. Tú marcas las prendas que ves con categoría y color.';

  @override
  String get inspoResultComplete =>
      'Tienes una prenda parecida para cada elemento.';

  @override
  String inspoResultPartial(Object have, Object total) {
    return 'Tienes algo parecido para $have de $total prendas.';
  }

  @override
  String get inspoShoppingNote => 'Añadido desde el tablero de inspiración';

  @override
  String get inspoUntitled => 'Inspiración';

  @override
  String get journalAdd => 'Añadir al diario';

  @override
  String get journalDeleteMessage =>
      'La entrada y su foto se eliminan de este dispositivo.';

  @override
  String get journalDeleteTitle => '¿Eliminar esta entrada?';

  @override
  String get journalEmptyMessage =>
      'Guarda los conjuntos que has llevado con fotos y notas.';

  @override
  String get journalEmptyTitle => 'Tu diario está vacío';

  @override
  String get journalFilterNone => 'Ninguna entrada coincide con este filtro.';

  @override
  String get journalFilterPhoto => 'Con foto';

  @override
  String get journalNeedContent => 'Añade un conjunto, una foto o una nota.';

  @override
  String get journalOutfitOptional => 'Elegir conjunto (opcional)';

  @override
  String get journalPhotoCamera => 'Con la cámara';

  @override
  String get journalPhotoConfirmMessage =>
      'La foto solo se guarda en tu diario de este dispositivo.';

  @override
  String get journalPhotoConfirmTitle => '¿Añadir esta foto?';

  @override
  String get journalPhotoFailed =>
      'No se pudo procesar la foto. Prueba con otra.';

  @override
  String get journalPhotoGallery => 'De la galería';

  @override
  String get journalPhotoNote =>
      'Solo se usa la imagen que eliges; se usa el selector de fotos del sistema, sin acceso a la galería.';

  @override
  String get journalPrivate =>
      'Tu diario es privado: se queda en este dispositivo y no se comparte.';

  @override
  String get locationsAdd => 'Añadir ubicación';

  @override
  String get locationsAll => 'Todas';

  @override
  String get locationsAssign => 'Mover prendas aquí';

  @override
  String locationsAssignTitle(Object name) {
    return 'Mover a $name';
  }

  @override
  String locationsAssigned(Object count) {
    return '$count prendas movidas.';
  }

  @override
  String get locationsDefault => 'predeterminado';

  @override
  String locationsDeleteBody(Object count, Object target) {
    return 'Las $count prendas de aquí se moverán a «$target».';
  }

  @override
  String get locationsDeleteTitle => '¿Eliminar la ubicación?';

  @override
  String locationsDeleted(Object count) {
    return 'Ubicación eliminada, $count prendas movidas.';
  }

  @override
  String get locationsIntro =>
      'Organiza tu ropa por armario, casa y trastero. Si eliminas una ubicación, sus prendas pasan al armario predeterminado; no se elimina ninguna prenda.';

  @override
  String get locationsKindCloset => 'Armario';

  @override
  String get locationsKindHome => 'Otra casa';

  @override
  String get locationsKindStorage => 'Trastero';

  @override
  String get locationsMoveDown => 'Bajar';

  @override
  String get locationsMoveUp => 'Subir';

  @override
  String get locationsName => 'Nombre de la ubicación';

  @override
  String get locationsShowInWardrobe => 'Mostrar en el armario';

  @override
  String get moodBold => 'Atrevido';

  @override
  String get moodBoldDesc => 'Colores y estampados intensos.';

  @override
  String get moodClassic => 'Clásico';

  @override
  String get moodClassicDesc => 'Colores neutros y prendas elegantes.';

  @override
  String get moodEnergetic => 'Enérgico';

  @override
  String get moodEnergeticDesc => 'Colores vivos y brillantes.';

  @override
  String get moodIntro =>
      '¿Cómo quieres sentirte hoy? Tu elección orienta las sugerencias; no te etiqueta.';

  @override
  String get moodMinimal => 'Minimalista';

  @override
  String get moodMinimalDesc => 'Liso, neutro y sencillo.';

  @override
  String get moodNote =>
      'El estado de ánimo solo suma puntos según colores y tipos de prenda.';

  @override
  String get moodRelaxed => 'Relajado';

  @override
  String get moodRelaxedDesc => 'Prendas informales y cómodas.';

  @override
  String get moodRomantic => 'Romántico';

  @override
  String get moodRomanticDesc =>
      'Tonos suaves, estampados florales y prendas fluidas.';

  @override
  String get moodSporty => 'Deportivo';

  @override
  String get moodSportyDesc => 'Prendas que permiten moverse.';

  @override
  String get moodTitle => 'Estado de ánimo';

  @override
  String get notifChannelReminders => 'Recordatorios';

  @override
  String get notifChannelRemindersDesc =>
      'Recordatorios de planes de outfits y estilo diario';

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
  String get optimizeDays => 'días';

  @override
  String optimizeInsufficient(Object days, Object threshold) {
    return 'Tu historial abarca $days días, aún no basta para un umbral de $threshold días. Los resultados no son concluyentes.';
  }

  @override
  String get optimizeIntro =>
      'Mira la ropa que no te pones desde hace tiempo, según tus registros reales de uso, y añádela si quieres a una lista para donar, vender o arreglar.';

  @override
  String optimizeLastWorn(Object date, Object days) {
    return 'Última vez: $date (hace $days días)';
  }

  @override
  String optimizeNeverWorn(Object days) {
    return 'Sin registros de uso · en tu armario desde hace $days días';
  }

  @override
  String get optimizeNotAnOrder =>
      'Son solo sugerencias; no tienes que eliminar ni comprar nada.';

  @override
  String optimizeThreshold(Object days) {
    return '$days días';
  }

  @override
  String get optimizeThresholdCustom => 'Personalizado';

  @override
  String optimizeTooNew(Object count) {
    return '$count prendas recientes aún no se evalúan.';
  }

  @override
  String optimizeUnusedSummary(Object count, Object days) {
    return 'Sin usar en $days días: $count prendas.';
  }

  @override
  String get optimizeUnusedTitle => 'Prendas sin usar';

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
  String get outfitsEmptyFavTitle => 'No hay conjuntos favoritos';

  @override
  String get outfitsEmptyMessage =>
      'Crea tu primer conjunto con tu armario o pide una sugerencia.';

  @override
  String get outfitsEmptyTitle => 'Aún no hay conjuntos';

  @override
  String get outfitsModes => 'Modos de conjunto';

  @override
  String get outfitsMoreModes => 'Más herramientas';

  @override
  String get outfitsSaved => 'Conjuntos guardados';

  @override
  String get packingEssCharger => 'Cargador';

  @override
  String get packingEssGloves => 'Guantes';

  @override
  String get packingEssRainLayer => 'Chubasquero';

  @override
  String get packingEssSleepwear => 'Pijama';

  @override
  String get packingEssSocks => 'Calcetines (pares)';

  @override
  String get packingEssSwimwear => 'Bañador';

  @override
  String get packingEssThermal => 'Primera capa térmica';

  @override
  String get packingEssToiletries => 'Neceser';

  @override
  String get packingEssUmbrella => 'Paraguas';

  @override
  String get packingEssUnderwear => 'Ropa interior';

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
  String get pickerEmpty => 'No hay prendas para elegir.';

  @override
  String pickerMax(Object count) {
    return 'Puedes seleccionar hasta $count prendas.';
  }

  @override
  String pickerSelected(Object count) {
    return '$count seleccionados';
  }

  @override
  String get pollAnonymous => 'Votación anónima';

  @override
  String get pollAnonymousHelp =>
      'Si está activado, ni siquiera tú ves quién votó qué; solo se muestran los totales.';

  @override
  String get pollAnonymousOn => 'Esta encuesta es anónima.';

  @override
  String get pollClose => 'Terminar la encuesta ahora';

  @override
  String get pollClosed => 'Encuesta terminada';

  @override
  String get pollCreate => 'Iniciar encuesta';

  @override
  String get pollCreated => 'Encuesta iniciada.';

  @override
  String pollDays(Object n) {
    return '$n días';
  }

  @override
  String get pollDelete => 'Eliminar encuesta';

  @override
  String get pollDeleteBody =>
      'La encuesta y sus resultados se eliminan de forma permanente.';

  @override
  String get pollDuration => 'Duración';

  @override
  String get pollErrorDuration => 'La duración debe ser inferior a 14 días.';

  @override
  String get pollErrorInvitees => 'Invita al menos a una persona (máximo 50).';

  @override
  String get pollErrorOptions => 'Elige entre 2 y 4 conjuntos.';

  @override
  String get pollErrorTitle => 'Escribe un título (máximo 120 caracteres).';

  @override
  String get pollIntro =>
      'Elige de 2 a 4 conjuntos y deja que tu familia vote cuál ponerte. Cada persona vota una vez.';

  @override
  String get pollInvited => 'Encuestas a las que te invitaron';

  @override
  String get pollInvitedEmpty => 'Ninguna encuesta te ha invitado.';

  @override
  String get pollInvitees => '¿Quién debe votar?';

  @override
  String get pollMine => 'Tus encuestas';

  @override
  String get pollMineEmpty => 'Aún no has iniciado ninguna encuesta.';

  @override
  String get pollNeedOutfits =>
      'Necesitas al menos 2 conjuntos guardados para una encuesta.';

  @override
  String get pollNew => 'Nueva encuesta';

  @override
  String get pollNoPeople =>
      'No hay familiares para invitar. Primero añade a alguien en Perfil > Familia.';

  @override
  String get pollNoPhotos =>
      'No se añaden fotos a la encuesta; solo se comparten los nombres del conjunto y las prendas.';

  @override
  String pollOpenUntil(Object time) {
    return 'Abierta hasta $time';
  }

  @override
  String get pollPickOutfits => 'Elige los conjuntos (2–4)';

  @override
  String get pollResultsPending =>
      'Los resultados los calcula el servidor cuando termina la encuesta.';

  @override
  String pollResultsTotal(Object n) {
    return 'Votos totales: $n';
  }

  @override
  String get pollTitle => 'Pregunta';

  @override
  String get pollVote => 'Votar por este';

  @override
  String get pollVoted => 'Tu voto quedó registrado.';

  @override
  String pollVotes(Object n) {
    return '$n votos';
  }

  @override
  String get pollYourVote => 'Tu voto';

  @override
  String get premiumActivated =>
      'Premium fue verificado por el servidor y está activo.';

  @override
  String get premiumBuy => 'Suscribirse';

  @override
  String get premiumErrNetwork =>
      'Sin conexión; la compra se verificará más tarde.';

  @override
  String get premiumErrNotConfigured =>
      'La verificación de suscripción no está configurada en el servidor en esta versión.';

  @override
  String get premiumErrOtherAccount =>
      'Esta compra está vinculada a otra cuenta.';

  @override
  String get premiumErrSignIn => 'Inicia sesión para comprar o restaurar.';

  @override
  String get premiumErrStore =>
      'No se pudo completar la transacción de la tienda.';

  @override
  String get premiumErrUnknownProduct => 'Este producto no se reconoce.';

  @override
  String get premiumErrVerify =>
      'No se pudo verificar la compra; Premium no se activó. La tienda la reenviará.';

  @override
  String get premiumFreeForever =>
      'Añadir ropa y conjuntos, el calendario, las estadísticas básicas, la lista de compras y todas las funciones del dispositivo son gratis e ilimitadas.';

  @override
  String get premiumManage => 'Gestionar / cancelar suscripción';

  @override
  String get premiumNotActive =>
      'La compra se registró pero la suscripción no está activa ahora.';

  @override
  String get premiumNoteAdult =>
      'Las compras solo se hacen desde la cuenta de un adulto.';

  @override
  String get premiumNoteData =>
      'Si Premium termina tus datos no se borran; puedes verlos y exportarlos, solo se detienen las nuevas acciones de pago.';

  @override
  String get premiumNoteNoAds => 'La app no tiene anuncios.';

  @override
  String get premiumPending =>
      'Tu pago está pendiente. Premium no se activará hasta que la tienda lo confirme.';

  @override
  String get premiumRestore => 'Restaurar compras';

  @override
  String get premiumRestored =>
      'El estado de tu suscripción se actualizó desde el servidor.';

  @override
  String get premiumSignIn =>
      'Para suscribirte necesitas una cuenta. Como invitado puedes seguir usando todas las funciones gratuitas.';

  @override
  String get premiumStatusActive => 'Premium activo';

  @override
  String get premiumStatusFree => 'Plan gratuito';

  @override
  String get premiumStoreTerms =>
      'El precio, el periodo de prueba y las condiciones de renovación los muestra la tienda en la pantalla de pago. Puedes cancelar cuando quieras en la tienda.';

  @override
  String get premiumStoreUnavailable =>
      'Ahora no se pueden cargar las suscripciones de la tienda o no están configuradas en esta versión. No se muestra precio y no se puede comprar.';

  @override
  String get premiumTableChat => 'Chat de estilo con IA';

  @override
  String get premiumTableFree => 'Gratis';

  @override
  String premiumTableLimits(Object d, Object m) {
    return '$d/día · $m/mes';
  }

  @override
  String get premiumTableLocal => 'Funciones del dispositivo';

  @override
  String get premiumTableNote =>
      'Los límites del servidor vienen de su configuración y pueden cambiar; tu cupo restante se muestra en cada función.';

  @override
  String get premiumTablePremium => 'Premium';

  @override
  String get premiumTableRecognition => 'Reconocimiento de ropa en el servidor';

  @override
  String get premiumTableTryOn => 'Prueba virtual';

  @override
  String get premiumTableUnlimitedLocal => 'Gratis';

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
  String quotaDay(Object n) {
    return 'Quedan $n hoy';
  }

  @override
  String quotaMonth(Object n) {
    return 'Quedan $n este mes';
  }

  @override
  String quotaReset(Object date) {
    return 'Se renueva: $date';
  }

  @override
  String get quotaUnknown => 'Cupo restante aún desconocido';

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
  String get settingsLanguageSystem => 'Idioma del dispositivo';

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
  String get sizesAddBrand => 'Añadir talla';

  @override
  String get sizesBrand => 'Marca';

  @override
  String get sizesCategory => 'Categoría';

  @override
  String get sizesFit => '¿Qué tal quedó?';

  @override
  String get sizesFitGood => 'Queda bien';

  @override
  String get sizesFitLarge => 'Grande';

  @override
  String get sizesFitSmall => 'Pequeña';

  @override
  String get sizesHistory => 'Historial de tallas por marca / categoría';

  @override
  String get sizesHistoryEmpty => 'Aún no hay entradas.';

  @override
  String get sizesIntro =>
      'Guarda tu historial de tallas y, si quieres, tus medidas. Los datos se quedan en este dispositivo.';

  @override
  String get sizesInvalid => 'Introduce un valor válido.';

  @override
  String get sizesMChest => 'Pecho';

  @override
  String get sizesMFoot => 'Largo del pie';

  @override
  String get sizesMHeight => 'Altura';

  @override
  String get sizesMHips => 'Cadera';

  @override
  String get sizesMInseam => 'Tiro interior';

  @override
  String get sizesMShoulder => 'Ancho de hombros';

  @override
  String get sizesMWaist => 'Cintura';

  @override
  String get sizesMeasurements => 'Medidas';

  @override
  String get sizesMeasurementsOptional =>
      'Totalmente opcionales; puedes borrarlas cuando quieras.';

  @override
  String get sizesNoGuarantee =>
      'Esta guía solo muestra tu propio historial; no garantiza la talla de lo que compres. Cada marca talla distinto.';

  @override
  String get sizesNotSet => 'Sin indicar';

  @override
  String get sizesSize => 'Talla';

  @override
  String get sizesSizeHint => 'p. ej. M, 38, 42';

  @override
  String get sizesSystem => 'Sistema de tallas';

  @override
  String get sizesUsual => 'Tu talla habitual';

  @override
  String get sizesUsualNone =>
      'Añade tallas con una categoría marcadas como «queda bien» para ver un resumen aquí.';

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
  String get stats2ByCategory => 'Usos por tipo';

  @override
  String get stats2ByColor => 'Usos por familia de color';

  @override
  String get stats2CostPerWear => 'Coste por uso';

  @override
  String stats2CpwAvg(Object value) {
    return 'Media: $value';
  }

  @override
  String get stats2CpwNone =>
      'Para calcularlo necesitas prendas con precio usadas al menos una vez.';

  @override
  String stats2CpwNote(Object priced, Object total) {
    return 'Se conoce el precio de $priced de $total prendas; solo cuentan esas.';
  }

  @override
  String get stats2DataNote =>
      'Todas las cifras salen solo de tus registros reales en este dispositivo; sin estimaciones ni datos de ejemplo.';

  @override
  String get stats2Monthly => 'Usos mensuales (últimos 12 meses)';

  @override
  String get stats2MostUsed => 'Lo más usado';

  @override
  String get stats2NoWears =>
      'Aún no hay registros de uso. Aparecerán cuando confirmes un conjunto como usado en el calendario.';

  @override
  String get stats2Yearly => 'Usos anuales';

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
  String get style2AvoidedColors => 'Colores que evitas';

  @override
  String get style2AvoidedColorsHint =>
      'Las prendas de estos colores no se sugieren con reglas estrictas y pierden puntos con reglas flexibles.';

  @override
  String get style2AvoidedMaterials => 'Materiales que evitas';

  @override
  String get style2City => 'Tu ciudad';

  @override
  String get style2CityHint =>
      'Se usa como ciudad predeterminada para el tiempo manual; no se pide permiso de ubicación.';

  @override
  String get style2EditBasic => 'Editar estilos y colores favoritos';

  @override
  String get style2FavMaterials => 'Materiales que te gustan';

  @override
  String get style2Intro =>
      'Decide cómo se crean las sugerencias. Tus ajustes se quedan en este dispositivo y puedes restablecerlos cuando quieras.';

  @override
  String get style2Learning => 'Aprendizaje';

  @override
  String style2LearningCount(Object n) {
    return 'Valoraciones guardadas: $n';
  }

  @override
  String get style2LearningDesc =>
      'Solo se usan las valoraciones que das de forma explícita; desactivado, no se guarda ninguna.';

  @override
  String get style2LearningToggle => 'Aprender de mis valoraciones';

  @override
  String get style2LengthUnit => 'Longitud';

  @override
  String get style2MaterialCashmere => 'Cachemira';

  @override
  String get style2MaterialCotton => 'Algodón';

  @override
  String get style2MaterialDenim => 'Denim';

  @override
  String get style2MaterialFleece => 'Forro polar';

  @override
  String get style2MaterialKnit => 'Punto';

  @override
  String get style2MaterialLeather => 'Cuero';

  @override
  String get style2MaterialLinen => 'Lino';

  @override
  String get style2MaterialNylon => 'Nailon';

  @override
  String get style2MaterialPolyester => 'Poliéster';

  @override
  String get style2MaterialSilk => 'Seda';

  @override
  String get style2MaterialSuede => 'Ante';

  @override
  String get style2MaterialSyntheticLeather => 'Polipiel';

  @override
  String get style2MaterialViscose => 'Viscosa';

  @override
  String get style2MaterialWool => 'Lana';

  @override
  String get style2MaterialsNote =>
      'El material solo se usa si se indicó en la prenda.';

  @override
  String get style2Reset => 'Restablecer lo aprendido';

  @override
  String get style2ResetConfirm => 'Restablecer';

  @override
  String get style2ResetDone => 'Aprendizaje restablecido';

  @override
  String get style2ResetMessage =>
      'Se eliminan todas tus valoraciones. Tus preferencias y conjuntos se conservan.';

  @override
  String get style2SizeSystem => 'Sistema de tallas';

  @override
  String get style2Strictness => 'Flexibilidad de las reglas';

  @override
  String get style2StrictnessRelaxed => 'Flexibles';

  @override
  String get style2StrictnessRelaxedDesc =>
      'Estas reglas solo bajan la puntuación; verás más conjuntos y más atrevidos.';

  @override
  String get style2StrictnessStrict => 'Estrictas';

  @override
  String get style2StrictnessStrictDesc =>
      'La armonía de colores, la ocasión y lo que evitas son reglas firmes.';

  @override
  String get style2TempUnit => 'Temperatura';

  @override
  String get style2UnitC => '°C';

  @override
  String get style2UnitCm => 'cm';

  @override
  String get style2UnitF => '°F';

  @override
  String get style2UnitIn => 'pulgadas';

  @override
  String get style2UnitKg => 'kg';

  @override
  String get style2UnitLb => 'lb';

  @override
  String get style2Units => 'Sistema de tallas y unidades';

  @override
  String get style2WeightUnit => 'Peso';

  @override
  String get suggest2Disclaimer =>
      'La puntuación muestra cuánto se ajusta el conjunto a las reglas; nunca te evalúa a ti ni a tu aspecto. La decisión final siempre es tuya.';

  @override
  String get suggest2Dislike => 'No me gusta';

  @override
  String get suggest2FeedbackDisliked =>
      'Gracias; este conjunto no se volverá a sugerir.';

  @override
  String get suggest2FeedbackLearningOff =>
      'El aprendizaje está desactivado; no se guardó la opinión. Puedes activarlo en tu perfil de estilo.';

  @override
  String get suggest2FeedbackLiked =>
      'Gracias; las sugerencias similares aparecerán antes.';

  @override
  String get suggest2Intro =>
      'Las sugerencias se crean en este dispositivo con las prendas limpias de tu armario y se puntúan con reglas claras según el tiempo, la ocasión, el estado de ánimo y tus preferencias. Puedes fijar prendas y cambiar una sola.';

  @override
  String get suggest2Like => 'Me gusta';

  @override
  String get suggest2Lock => 'Fijar esta prenda';

  @override
  String get suggest2LockPick => 'Elige la prenda que quieres llevar';

  @override
  String get suggest2Locked => 'Prendas fijadas';

  @override
  String suggest2MissingFiltered(Object slot) {
    return 'No queda ninguna prenda tras tus preferencias y reglas: $slot. Puedes flexibilizar las reglas en tu perfil de estilo.';
  }

  @override
  String get suggest2MissingLockBodyConflict =>
      'Una prenda de una pieza no se puede fijar junto con una parte de arriba o de abajo.';

  @override
  String suggest2MissingLockConflict(Object slot) {
    return 'No se pueden fijar dos prendas en el mismo lugar: $slot.';
  }

  @override
  String get suggest2MissingNoMore =>
      'No quedan más conjuntos válidos para mostrar.';

  @override
  String get suggest2More => 'Mostrar otras sugerencias';

  @override
  String suggest2OneFiveCount(Object n) {
    return '$n conjuntos distintos';
  }

  @override
  String get suggest2OneFiveFewer =>
      'Estos son los conjuntos válidos posibles con tus prendas limpias y combinables.';

  @override
  String get suggest2OneFiveIntro =>
      'Elige una prenda y se crearán hasta cinco conjuntos distintos con ella. Si no hay suficientes válidos, se mostrarán menos.';

  @override
  String get suggest2OneFivePick => 'Elegir prenda';

  @override
  String get suggest2ReasonColor => 'Colores';

  @override
  String get suggest2ReasonComfort => 'No es cómodo';

  @override
  String get suggest2ReasonOccasion => 'No encaja con la ocasión';

  @override
  String get suggest2ReasonOther => 'Otro';

  @override
  String get suggest2ReasonStyle => 'No es mi estilo';

  @override
  String get suggest2ReasonTitle => '¿Por qué no?';

  @override
  String get suggest2ReasonWeather => 'No es adecuado para el tiempo';

  @override
  String get suggest2RefreshIntro =>
      'Mantén la base de un conjunto anterior y ve alternativas de calzado, abrigo y accesorios.';

  @override
  String get suggest2RefreshNone =>
      'No hay alternativa limpia y combinable para este lugar.';

  @override
  String get suggest2RefreshSaveVariant => 'Guardar variante';

  @override
  String get suggest2ReplaceIntro =>
      'Cambia una sola prenda de un conjunto guardado; las demás se mantienen y las alternativas se vuelven a puntuar.';

  @override
  String get suggest2ReplaceNone =>
      'No hay otra opción limpia que combine con el resto de prendas.';

  @override
  String get suggest2ReplacePiece => 'Cambiar esta prenda';

  @override
  String get suggest2ReplaceRemoved =>
      'Este conjunto tiene una prenda que ya no está en tu armario; edita primero el conjunto.';

  @override
  String get suggest2ReplaceResult => 'Nuevo conjunto';

  @override
  String get suggest2ReplaceSaveNew => 'Guardar como nuevo conjunto';

  @override
  String suggest2ReplaceTitle(Object slot) {
    return 'Alternativas: $slot';
  }

  @override
  String get suggest2ReplaceUpdate => 'Actualizar este conjunto';

  @override
  String get suggest2ReplaceUpdateMsg =>
      'Las prendas del conjunto cambiarán. Los planes pasados del calendario conservan su vista guardada.';

  @override
  String get suggest2ReplaceWhich => '¿Qué prenda quieres cambiar?';

  @override
  String get suggest2Restart => 'Empezar de nuevo';

  @override
  String get suggest2ScoreAvoidedColor =>
      'Contiene un color que evitas (regla flexible).';

  @override
  String get suggest2ScoreAvoidedColorLocked =>
      'La prenda fijada es de un color que evitas.';

  @override
  String get suggest2ScoreAvoidedMaterial =>
      'Contiene un material que evitas (regla flexible).';

  @override
  String suggest2ScoreDressCode(Object code, Object event) {
    return '$event · código de vestimenta: $code.';
  }

  @override
  String get suggest2ScoreFavColor => 'Incluye tus colores favoritos.';

  @override
  String get suggest2ScoreFavMaterial => 'Materiales que te gustan.';

  @override
  String get suggest2ScoreFavorites => 'Incluye tus prendas favoritas.';

  @override
  String suggest2ScoreLabel(Object score) {
    return 'Puntuación $score';
  }

  @override
  String get suggest2ScoreLearned =>
      'Ajustado según tus valoraciones anteriores.';

  @override
  String get suggest2ScoreLikedBefore => 'Este conjunto ya te gustó.';

  @override
  String suggest2ScoreMood(Object mood) {
    return 'Encaja con el estado de ánimo elegido: $mood.';
  }

  @override
  String get suggest2ScoreNote =>
      'La puntuación es solo la suma de los elementos anteriores; nada es aleatorio.';

  @override
  String suggest2ScoreOccasionMismatch(Object occasion) {
    return 'Algunas prendas no están marcadas para $occasion.';
  }

  @override
  String get suggest2ScoreRecentRepeat =>
      'Este conjunto se sugirió o guardó hace poco.';

  @override
  String suggest2ScoreRotation(Object n) {
    return 'Las prendas se han usado $n veces en total; las menos usadas van primero.';
  }

  @override
  String get suggest2ScoreStyle => 'Encaja con los estilos de tu perfil.';

  @override
  String get suggest2ScoreWeatherHeavy => 'Hay prendas gruesas para el calor.';

  @override
  String get suggest2ScoreWeatherLight => 'Prendas ligeras para el calor.';

  @override
  String get suggest2ScoreWeatherNoOuter =>
      'Sin prenda de abrigo con fresco o frío.';

  @override
  String get suggest2ScoreWeatherOuter =>
      'Lleva prenda de abrigo para el fresco o el frío.';

  @override
  String get suggest2ScoreWeatherWarm => 'Prendas abrigadas para el frío.';

  @override
  String get suggest2ScoreWeatherWetBad =>
      'Calzado poco adecuado para la lluvia.';

  @override
  String get suggest2ScoreWeatherWetGood => 'Prendas adecuadas para la lluvia.';

  @override
  String get suggest2ScoreWeatherWindy =>
      'Prendas que pueden volarse con el viento.';

  @override
  String get suggest2Unlock => 'Quitar fijación';

  @override
  String suggest2ValidCount(Object n) {
    return '$n conjuntos válidos';
  }

  @override
  String get suggest2WarnNoOuter =>
      'Hace frío, pero no hay ninguna prenda de abrigo limpia adecuada.';

  @override
  String get suggest2WhyScore => '¿Por qué esta puntuación?';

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
  String get supportNotConfigured =>
      'Aún no se ha configurado un correo de soporte para esta versión. Puedes usar el contacto del desarrollador en la página de la tienda.';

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
  String syncBytes(Object size) {
    return 'Datos enviados desde este dispositivo: $size';
  }

  @override
  String get syncConflictApply => 'Aplicar selección';

  @override
  String syncConflictCloud(Object v) {
    return 'Nube: $v';
  }

  @override
  String get syncConflictDeleted =>
      'Eliminación (eliminado en un dispositivo, cambiado en otro)';

  @override
  String syncConflictDevice(Object v) {
    return 'Este dispositivo: $v';
  }

  @override
  String syncConflictItem(Object name) {
    return 'Conflicto: $name';
  }

  @override
  String get syncConflictsTitle => 'Conflictos que esperan tu decisión';

  @override
  String get syncConsentBody =>
      'Si lo activas, tus datos de prendas, conjuntos, calendario, listas y preferencias se guardan en tu cuenta y se sincronizan con tus otros dispositivos. Estos datos no se envían a la IA ni a analíticas. Puedes desactivarlo cuando quieras.';

  @override
  String get syncConsentTitle => 'Copia en la nube';

  @override
  String get syncConsentToggle => 'Guardar y sincronizar en mi cuenta';

  @override
  String get syncErrorWifiRequired =>
      'La opción solo Wi-Fi está activada y ahora no hay conexión Wi-Fi.';

  @override
  String get syncGateNoConsent =>
      'Activa primero el consentimiento de copia en la nube para sincronizar.';

  @override
  String syncLast(Object time) {
    return 'Última sincronización: $time';
  }

  @override
  String get syncNever => 'Aún no se ha sincronizado.';

  @override
  String get syncNoteFairUse =>
      'La copia básica es gratuita. Si se supera el límite de uso justo, tus datos locales no se borran; solo se detienen las nuevas subidas.';

  @override
  String get syncNoteOffKeepsLocal =>
      'Si desactivas la copia, no empieza ninguna sincronización nueva; los datos de este dispositivo se quedan como están.';

  @override
  String get syncNotePhotos =>
      'En esta versión, las fotos de las prendas se quedan solo en este dispositivo; en la nube se guardan los datos de las prendas.';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String syncQueue(Object failed, Object pending) {
    return 'Pendientes: $pending · Fallidos: $failed';
  }

  @override
  String syncReport(
    Object conflicts,
    Object merged,
    Object pulled,
    Object pushed,
  ) {
    return 'Última ronda: $pushed enviados, $pulled recibidos, $merged combinados, $conflicts conflictos';
  }

  @override
  String get syncWifiOnly => 'Sincronizar solo con Wi-Fi';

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
  String get travelAddItem => 'Añadir artículo';

  @override
  String travelChecklist(Object packed, Object total) {
    return 'Lista de equipaje ($packed/$total)';
  }

  @override
  String get travelCreatePlan => 'Guardar y crear el plan';

  @override
  String travelDays(Object count) {
    return '$count días';
  }

  @override
  String get travelDecrease => 'Reducir';

  @override
  String get travelDestination => 'Ciudad de destino';

  @override
  String get travelEdit => 'Editar viaje';

  @override
  String get travelEmptyBody =>
      'Añade un viaje y prepararemos conjuntos día a día y una lista de equipaje con las prendas limpias de tu armario.';

  @override
  String get travelEmptyTitle => 'Aún no hay viajes';

  @override
  String get travelEvents => 'Actividades';

  @override
  String get travelFewPieces => 'Variedad con menos prendas';

  @override
  String get travelFewPiecesHelp =>
      'Si está activado, las mismas prendas se reutilizan en días distintos; si no, se eligen tantas prendas diferentes como sea posible.';

  @override
  String get travelGarmentRemoved => 'Prenda eliminada';

  @override
  String get travelIncrease => 'Aumentar';

  @override
  String get travelItemName => 'Nombre';

  @override
  String get travelKind => 'Tipo de viaje';

  @override
  String get travelKindBeach => 'Playa';

  @override
  String get travelKindBusiness => 'Negocios';

  @override
  String get travelKindCamping => 'Acampada';

  @override
  String get travelKindCity => 'Ciudad';

  @override
  String get travelKindSki => 'Esquí';

  @override
  String get travelLaundry => 'Hay posibilidad de lavar ropa';

  @override
  String travelLaundryHelp(Object days) {
    return 'Los conjuntos se repiten como mucho cada $days días.';
  }

  @override
  String get travelLimitInvalid => 'Introduce un peso válido.';

  @override
  String get travelLuggageLimit => 'Límite de equipaje (kg)';

  @override
  String get travelLuggageLimitNote =>
      'Introduce tú el límite; las normas de las aerolíneas no están incluidas en la app y nunca se suponen.';

  @override
  String get travelMaxTemp => 'Máxima °C';

  @override
  String get travelMinTemp => 'Mínima °C';

  @override
  String travelMissingAdded(Object count) {
    return '$count artículos añadidos a la lista de compras.';
  }

  @override
  String get travelMissingTitle =>
      'Faltan prendas: no hay prendas limpias adecuadas en tu armario';

  @override
  String get travelMissingToShopping => 'Añadir a la lista de compras';

  @override
  String get travelName => 'Nombre del viaje';

  @override
  String get travelNew => 'Nuevo viaje';

  @override
  String get travelNoWeather =>
      'No se han introducido condiciones meteorológicas; el plan se basa en las fechas y el tipo de viaje.';

  @override
  String get travelNotFound =>
      'No se ha encontrado este viaje o se ha eliminado.';

  @override
  String get travelPacked => 'En la maleta';

  @override
  String get travelPast => 'Viajes pasados';

  @override
  String get travelPlan => 'Conjuntos día a día';

  @override
  String get travelPlanNone =>
      'No se ha podido crear un plan. Revisa las prendas que faltan o asegúrate de que tu ropa esté limpia.';

  @override
  String get travelQuantity => 'Cantidad';

  @override
  String get travelRain => 'Se espera lluvia';

  @override
  String get travelRegenerate => 'Volver a crear el plan';

  @override
  String get travelRegenerated =>
      'El plan se ha vuelto a crear con tu armario actual.';

  @override
  String get travelReturn => 'Regreso: marcar lo que usé';

  @override
  String travelReturnConfirm(Object count) {
    return 'Completar el regreso ($count sucias)';
  }

  @override
  String travelReturnDone(Object count) {
    return '$count prendas marcadas como sucias.';
  }

  @override
  String get travelReturnIntro =>
      'Selecciona las prendas que usaste en el viaje. Solo las que elijas se marcan como sucias; el resto se queda igual.';

  @override
  String get travelReturnNothing =>
      'No hay prendas de tu armario en el equipaje.';

  @override
  String get travelReturned => 'Regresado';

  @override
  String travelReturnedNote(Object count) {
    return 'Has vuelto de este viaje; $count prendas se marcaron como usadas.';
  }

  @override
  String get travelSetWeight => 'Introducir peso';

  @override
  String get travelShare => 'Compartir';

  @override
  String get travelShareChecklist => 'Lista de equipaje:';

  @override
  String get travelShareCopy => 'Copiar';

  @override
  String get travelShareNote =>
      'Solo se comparte el texto de abajo; no se comparten fotos.';

  @override
  String get travelSharePreview => 'Vista previa para compartir';

  @override
  String get travelTempInvalid => 'Introduce un número entero entre -50 y 60.';

  @override
  String get travelUpcoming => 'Planificados';

  @override
  String get travelWeather => 'Condiciones meteorológicas';

  @override
  String get travelWeatherManual =>
      'No hay ningún servicio meteorológico conectado. Puedes introducir las condiciones que esperas; si lo dejas vacío, se usan las fechas y el tipo de viaje.';

  @override
  String travelWeatherSummary(Object max, Object min, Object season) {
    return 'Condiciones introducidas: $min…$max °C. Temporada del plan: $season.';
  }

  @override
  String get travelWeight => 'Peso del equipaje';

  @override
  String get travelWeightBlankUnknown => 'Déjalo vacío si no lo sabes.';

  @override
  String get travelWeightG => 'Peso (g)';

  @override
  String travelWeightKnown(Object kg) {
    return 'Pesos introducidos: $kg kg';
  }

  @override
  String travelWeightMissing(Object count, Object total) {
    return '$count de $total artículos no tienen peso; el total real puede ser mayor.';
  }

  @override
  String get travelWeightNote =>
      'El peso se calcula solo con los valores que introduces; puedes añadir la propia maleta como un artículo aparte.';

  @override
  String travelWeightOver(Object limit) {
    return 'Los pesos introducidos superan tu límite de $limit kg.';
  }

  @override
  String travelWeightUncertain(Object limit) {
    return 'Los pesos introducidos están por debajo de tu límite de $limit kg, pero el resultado no es seguro porque faltan algunos pesos.';
  }

  @override
  String get travelWeightUnknown => 'sin peso';

  @override
  String travelWeightWithin(Object limit) {
    return 'Todos los pesos introducidos; el total está dentro de tu límite de $limit kg.';
  }

  @override
  String get travelWind => 'Se espera viento';

  @override
  String get tryonCancel => 'Cancelar';

  @override
  String get tryonConsentDelete =>
      'Puedes borrar la foto y el resultado cuando quieras.';

  @override
  String get tryonConsentTitle => 'Permitir subir fotos para la prueba virtual';

  @override
  String get tryonConsentTraining =>
      'Tu foto no se usa para entrenar modelos ni para analítica.';

  @override
  String get tryonConsentUpload =>
      'La foto elegida se sube solo al área segura de tu cuenta y se envía al proveedor de prueba.';

  @override
  String get tryonCost =>
      'Cada prueba usa 1 crédito. Si falla, caduca o se cancela, el crédito se devuelve.';

  @override
  String get tryonDelete => 'Borrar resultado';

  @override
  String get tryonErrChild =>
      'La prueba virtual está desactivada en perfiles infantiles.';

  @override
  String get tryonErrConsent => 'Activa primero el permiso de prueba.';

  @override
  String get tryonErrGarment =>
      'Esta prenda no está en tu copia en la nube. Activa primero la copia en la nube y sincroniza.';

  @override
  String get tryonErrGeneric =>
      'No se pudo iniciar la prueba. No se usó crédito.';

  @override
  String get tryonErrNetwork => 'Sin conexión. No se usó crédito.';

  @override
  String get tryonErrNotConfigured =>
      'No hay proveedor de prueba configurado en esta versión. No se creó ningún trabajo, no se usó crédito y la foto subida se borró.';

  @override
  String get tryonErrQuota => 'Se agotaron tus créditos de prueba.';

  @override
  String get tryonErrSignIn => 'Inicia sesión para usar la prueba virtual.';

  @override
  String get tryonErrUpload => 'No se pudo subir la foto. No se usó crédito.';

  @override
  String get tryonFailedNote => 'El trabajo falló; tu crédito se devuelve.';

  @override
  String get tryonGarmentCloudNote =>
      'El servidor solo acepta tus propias prendas de la copia en la nube.';

  @override
  String get tryonGarmentPick => 'Elige una prenda';

  @override
  String get tryonGarmentTitle => 'Prenda a probar';

  @override
  String get tryonPhotoChange => 'Cambiar foto';

  @override
  String get tryonPhotoOwnConfirm =>
      'Esta foto es mía; no uso la foto de otra persona sin permiso.';

  @override
  String get tryonPhotoPick => 'Elige tu propia foto';

  @override
  String get tryonPhotoTitle => 'Tu foto';

  @override
  String get tryonRefunded => 'Tu crédito fue devuelto.';

  @override
  String tryonRetentionDays(Object n) {
    return 'La foto y el resultado se borran automáticamente tras $n días.';
  }

  @override
  String get tryonSignIn => 'La prueba virtual necesita una cuenta.';

  @override
  String get tryonStart => 'Iniciar prueba';

  @override
  String get tryonStatusCancelled => 'Cancelado';

  @override
  String get tryonStatusDone => 'Listo';

  @override
  String get tryonStatusFailed => 'Fallido';

  @override
  String get tryonStatusQueued => 'En cola';

  @override
  String get tryonStatusRunning => 'Procesando';

  @override
  String get tryonStatusUnknown => 'Estado desconocido';

  @override
  String get tryonWarnChild =>
      'Las fotos de cuerpo y la prueba virtual están desactivadas en perfiles infantiles.';

  @override
  String get tryonWarnNoScore =>
      'No se genera ninguna puntuación de cuerpo, aspecto o atractivo.';

  @override
  String get tryonWarnOwnPhoto =>
      'Usa solo tu propia foto; no subas la foto de otra persona sin permiso.';

  @override
  String get tryonWarnRetention =>
      'La foto subida y el resultado se guardan un tiempo limitado y luego se borran solos; puedes borrarlos antes.';

  @override
  String get tryonWarnSimulation =>
      'El resultado es una simulación visual, no una garantía de talla o ajuste.';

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
  String get weatherAltNote =>
      'Se te pedirá confirmación antes de sustituir el plan actual.';

  @override
  String get weatherAltTitle => 'Conjuntos alternativos';

  @override
  String get weatherCalendarIntro =>
      'Indica las condiciones de los próximos 7 días. Si un conjunto planificado no encaja con el tiempo, se sugiere una alternativa; tu plan nunca cambia sin tu aprobación.';

  @override
  String get weatherCity => 'Ciudad';

  @override
  String get weatherDialogHint =>
      'Solo se guarda lo que indicas; no es una previsión. Los campos vacíos se ignoran.';

  @override
  String get weatherDialogTitle => 'Condiciones meteorológicas';

  @override
  String get weatherEnter => 'Indicar';

  @override
  String get weatherInvalid => 'Introduce un valor válido.';

  @override
  String get weatherNoAlt =>
      'No hay alternativa adecuada para estas condiciones.';

  @override
  String get weatherNoProvider =>
      'En esta versión no hay previsión en directo; tú indicas las condiciones y las sugerencias se adaptan.';

  @override
  String get weatherNotSet => 'No se ha indicado el tiempo';

  @override
  String get weatherPlanOk =>
      'El conjunto planificado parece adecuado para estas condiciones.';

  @override
  String get weatherPrecip => 'Precipitaciones';

  @override
  String get weatherPrecipNone => 'Sin lluvia';

  @override
  String get weatherPrecipRain => 'Lluvia';

  @override
  String get weatherPrecipSnow => 'Nieve';

  @override
  String weatherSourceManual(Object time) {
    return 'Indicado manualmente · $time';
  }

  @override
  String weatherSourceManualPlace(Object place, Object time) {
    return '$place · indicado manualmente · $time';
  }

  @override
  String get weatherSuggestAlt => 'Sugerir una alternativa para el tiempo';

  @override
  String get weatherTempC => 'Temperatura (°C)';

  @override
  String get weatherTempF => 'Temperatura (°F)';

  @override
  String get weatherWind => 'Viento (km/h)';

  @override
  String weatherWindValue(Object v) {
    return 'Viento $v km/h';
  }

  @override
  String weekApplied(Object n, Object s) {
    return '$n días planificados, $s omitidos.';
  }

  @override
  String weekApply(Object n) {
    return 'Planificar los $n días elegidos';
  }

  @override
  String get weekApplyNote =>
      'Solo se planifican los días libres marcados; los que se planificaron mientras tanto se omiten.';

  @override
  String get weekEditDay => 'Editar este día';

  @override
  String get weekIntro =>
      'Obtén sugerencias para los días libres con un toque; intenta no repetir prendas entre días. Los días ya planificados no se tocan.';

  @override
  String get weekNext => 'Próxima semana';

  @override
  String get weekNoProposal => 'No hay un conjunto válido para este día.';

  @override
  String get weekOther => 'Otro';

  @override
  String weekOutfitName(Object date) {
    return 'Plan · $date';
  }

  @override
  String get weekPast => 'Día pasado';

  @override
  String get weekPropose => 'Sugerir para los días libres';

  @override
  String get weekReplaceConfirm => 'Sustituir';

  @override
  String weekReplaceMessage(Object date) {
    return 'Ya hay un plan para $date. ¿Sustituirlo por el nuevo conjunto?';
  }

  @override
  String get weekReplaceTitle => '¿Sustituir el plan?';

  @override
  String get weekRepropose => 'Volver a sugerir';

  @override
  String get weekThis => 'Esta semana';
}
