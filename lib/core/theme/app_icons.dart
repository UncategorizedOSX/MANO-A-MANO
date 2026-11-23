import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

/// Catálogo único de íconos (Lucide: trazo redondeado y consistente).
/// Los estados activos usan el mismo ícono con trazo más grueso (peso 600)
/// y el color de la marca. Cambiar un ícono se hace sólo acá.
///
/// Nota: se evaluó Phosphor, pero su versión actual no compila con Flutter 3.50
/// (extiende IconData, que ahora es `final`).
abstract final class AppIcons {
  // Navegación
  static const home = LucideIcons.house;
  static const homeActive = LucideIcons600.house;
  static const explore = LucideIcons.compass;
  static const exploreActive = LucideIcons600.compass;
  static const publish = LucideIcons600.plus;
  static const activity = LucideIcons.heart;
  static const activityActive = LucideIcons600.heart;
  static const profile = LucideIcons.userRound;
  static const profileActive = LucideIcons600.userRound;
  static const chevronRight = LucideIcons.chevronRight;
  static const expand = LucideIcons.chevronDown;
  static const close = LucideIcons.x;
  static const more = LucideIcons.ellipsis;
  static const settings = LucideIcons.settings;

  // Interacciones con historias
  static const accompany = LucideIcons.handHeart;
  static const accompanyActive = LucideIcons600.handHeart;
  static const comment = LucideIcons.messageCircle;
  static const share = LucideIcons.share2;
  static const save = LucideIcons.bookmark;
  static const saveActive = LucideIcons600.bookmark;
  static const help = LucideIcons.handCoins;
  static const send = LucideIcons.send;
  static const heart = LucideIcons.heart;
  static const heartFill = LucideIcons600.heart;

  // Estados y avisos
  static const urgent = LucideIcons.zap;
  static const schedule = LucideIcons.clock;
  static const resolved = LucideIcons.partyPopper;
  static const closed = LucideIcons.lock;
  static const hidden = LucideIcons.eyeOff;
  static const active = LucideIcons.circle;
  static const info = LucideIcons.info;
  static const update = LucideIcons.megaphone;
  static const helpReceived = LucideIcons.heartHandshake;
  static const thanks = LucideIcons600.heart;
  static const review = LucideIcons.listChecks;
  static const inbox = LucideIcons.inbox;
  static const offline = LucideIcons.cloudOff;
  static const brokenImage = LucideIcons.imageOff;
  static const searchOff = LucideIcons.search;
  static const savings = LucideIcons.piggyBank;
  static const stories = LucideIcons.bookOpenText;

  // Formularios y cuenta
  static const search = LucideIcons.search;
  static const edit = LucideIcons.pencil;
  static const write = LucideIcons.notebookPen;
  static const delete = LucideIcons.trash2;
  static const deleteForever = LucideIcons.trash;
  static const addPhoto = LucideIcons.imagePlus;
  static const camera = LucideIcons.camera;
  static const place = LucideIcons.mapPin;
  static const email = LucideIcons.mail;
  static const emailSent = LucideIcons.mailOpen;
  static const lock = LucideIcons.lockKeyhole;
  static const visibility = LucideIcons.eye;
  static const visibilityOff = LucideIcons.eyeOff;
  static const person = LucideIcons.userRound;
  static const birthday = LucideIcons.cake;
  static const logout = LucideIcons.logOut;
  static const copy = LucideIcons.copy;
  static const openExternal = LucideIcons.externalLink;

  // Reglas y moderación
  static const truth = LucideIcons.badgeCheck;
  static const forbidden = LucideIcons.ban;
  static const impersonation = LucideIcons.userX;
  static const privacy = LucideIcons.shieldCheck;
  static const moderation = LucideIcons.gavel;

  // Categorías
  static const catSalud = LucideIcons.stethoscope;
  static const catAlimentacion = LucideIcons.utensils;
  static const catVivienda = LucideIcons.house;
  static const catEmergencias = LucideIcons.siren;
  static const catFamilia = LucideIcons.users;
  static const catTrabajo = LucideIcons.briefcase;
  static const catEducacion = LucideIcons.graduationCap;
  static const catInfancia = LucideIcons.baby;
  static const catAdultosMayores = LucideIcons.armchair;
  static const catOtros = LucideIcons.circleEllipsis;

  // Formas de ayuda
  static const helpMoney = LucideIcons.coins;
  static const helpFood = LucideIcons.shoppingBasket;
  static const helpClothes = LucideIcons.shirt;
  static const helpMedicine = LucideIcons.pill;
  static const helpWork = LucideIcons.hammer;
  static const helpHousing = LucideIcons.bedDouble;
  static const helpCompany = LucideIcons.handshake;
  static const helpSpread = LucideIcons.megaphone;
  static const helpOther = LucideIcons.circleEllipsis;
}
