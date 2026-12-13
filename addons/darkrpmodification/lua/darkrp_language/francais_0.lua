-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_language/francais.lua



















local fr = {
     
    need_admin = "Il faut être admin pour %s.",
    need_sadmin = "Il faut être superadmin pour %s.",
    no_privilege = "Vous n'avez pas les droits pour faire ça.",
    no_jail_pos = "Aucune cellule de prison",
    invalid_x = "%s invalide ! %s",

     
    f1ChatCommandTitle = "Commandes du chat",
    f1Search = "Rechercher…",

     
    price = "Prix : %s%d",
    priceTag = "Prix : %s",
    reset_money = "%s a remis à zéro l'argent de tous les joueurs !",
    has_given = "%s vous a donné %s",
    you_gave = "Vous avez remis à %s la somme de %s",
    npc_killpay = "%s pour avoir tué un PNJ !",
    profit = "bénéfice",
    loss = "perte",
    Donate = "Donner",
    you_donated = "Vous avez donné %s à %s !",
    has_donated = "%s a donné %s !",

    deducted_x = "Retiré : %s%d",
    need_x = "Il faut %s%d",

    deducted_money = "Retiré : %s",
    need_money = "Il faut %s",

    payday_message = "Jour de paie ! Vous touchez %s.",
    payday_unemployed = "Pas de salaire : vous êtes sans emploi.",
    payday_missed = "Pas de paie cette fois, vous êtes en prison.",

    property_tax = "Taxe foncière ! %s",
    property_tax_cant_afford = "Vous n'avez pas pu payer la taxe foncière, vos biens vous ont été retirés !",
    taxday = "Jour des impôts ! %s%% de vos revenus sont prélevés.",

    found_cheque = "Vous encaissez un chèque de %s%s à votre nom, signé par %s.",
    cheque_details = "Ce chèque est au nom de %s.",
    cheque_torn = "Vous avez déchiré le chèque.",
    cheque_pay = "À l'ordre de : %s",
    signed = "Signé : %s",

    found_cash = "Vous ramassez %s%d !",
    found_money = "Vous ramassez %s !",

    owner_poor = "Le propriétaire (%s) n'a pas assez d'argent pour cette vente !",

     
    Wanted_text = "Recherché !",
    wanted = "Recherché par la police !\nMotif : %s",
    youre_arrested = "Vous êtes arrêté. Encore %d secondes de prison !",
    youre_arrested_by = "Vous avez été arrêté par %s.",
    youre_unarrested_by = "Vous avez été libéré par %s.",
    hes_arrested = "%s est en prison pour %d secondes !",
    hes_unarrested = "%s est sorti de prison !",
    warrant_ordered = "%s a lancé un mandat de perquisition contre %s. Motif : %s",
    warrant_request = "%s demande un mandat de perquisition contre %s\nMotif : %s",
    warrant_request2 = "Demande de mandat envoyée au maire %s !",
    warrant_approved = "Mandat de perquisition accordé contre %s !\nMotif : %s\nDemandé par : %s",
    warrant_approved2 = "Vous pouvez maintenant fouiller son domicile.",
    warrant_denied = "Le maire %s a refusé votre demande de mandat.",
    warrant_expired = "Le mandat de perquisition contre %s a expiré !",
    warrant_required = "Il faut un mandat pour ouvrir cette porte.",
    warrant_required_unfreeze = "Il faut un mandat pour débloquer cet objet.",
    warrant_required_unweld = "Il faut un mandat pour détacher cet objet.",
    wanted_by_police = "%s est recherché par la police !\nMotif : %s\nDemandé par : %s",
    wanted_by_police_print = "%s a lancé un avis de recherche contre %s, motif : %s",
    wanted_expired = "%s n'est plus recherché par la police.",
    wanted_revoked = "%s n'est plus recherché par la police.\nLevé par : %s",
    cant_arrest_other_cp = "Vous ne pouvez pas arrêter un autre policier !",
    must_be_wanted_for_arrest = "Le joueur doit être recherché pour être arrêté.",
    cant_arrest_fadmin_jailed = "Vous ne pouvez pas arrêter un joueur emprisonné par un admin.",
    cant_arrest_no_jail_pos = "Impossible d'arrêter quelqu'un : aucune cellule n'est définie !",
    cant_arrest_spawning_players = "Impossible d'arrêter un joueur qui vient d'apparaître.",

    suspect_doesnt_exist = "Ce suspect n'existe pas.",
    actor_doesnt_exist = "Le demandeur n'existe pas.",
    get_a_warrant = "demander un mandat",
    remove_a_warrant = "lever un mandat",
    make_someone_wanted = "lancer un avis de recherche",
    remove_wanted_status = "lever un avis de recherche",
    already_a_warrant = "Il y a déjà un mandat de perquisition contre ce suspect.",
    not_warranted = "Il n'y a aucun mandat de perquisition contre cette personne.",
    already_wanted = "Le suspect est déjà recherché.",
    not_wanted = "Le suspect n'est pas recherché.",
    need_to_be_cp = "Vous devez faire partie de la police.",
    suspect_must_be_alive_to_do_x = "Le suspect doit être en vie pour %s.",
    suspect_already_arrested = "Le suspect est déjà en prison.",

     
    health = "Santé : %s",
    job = "Métier : %s",
    salary = "Salaire : %s%s",
    wallet = "Portefeuille : %s%s",
    weapon = "Arme : %s",
    kills = "Éliminations : %s",
    deaths = "Morts : %s",
    rpname_changed = "%s s'appelle maintenant %s",
    disconnected_player = "Joueur déconnecté",
    player = "joueur",

     
    need_to_be_before = "Vous devez d'abord être %s pour devenir %s",
    need_to_make_vote = "Il faut un vote pour devenir %s !",
    team_limit_reached = "Impossible de devenir %s : plus de place dans ce métier",
    wants_to_be = "%s\nveut devenir\n%s",
    has_not_been_made_team = "%s n'est pas devenu %s !",
    job_has_become = "%s est maintenant %s !",

     
    meteor_approaching = "ALERTE : une pluie de météores approche !",
    meteor_passing = "La pluie de météores s'éloigne.",
    meteor_enabled = "Les pluies de météores sont activées.",
    meteor_disabled = "Les pluies de météores sont désactivées.",
    earthquake_report = "Séisme signalé, magnitude %s Mw",
    earthtremor_report = "Secousse signalée, magnitude %s Mw",

     
    keys_allowed_to_coown = "Vous pouvez devenir copropriétaire\n({touche:+reload} avec les clés, ou {touche:gm_showteam}, pour devenir copropriétaire)\n",
    keys_other_allowed = "Copropriétaires autorisés :",
    keys_allow_ownership = "({touche:+reload} avec les clés, ou {touche:gm_showteam}, pour autoriser l'achat)",
    keys_disallow_ownership = "({touche:+reload} avec les clés, ou {touche:gm_showteam}, pour interdire l'achat)",
    keys_owned_by = "Propriétaire :",
    keys_unowned = "À vendre\n({touche:+reload} avec les clés, ou {touche:gm_showteam}, pour l'acheter)",
    keys_everyone = "({touche:+reload} avec les clés, ou {touche:gm_showteam}, pour l'ouvrir à tous)",
    door_unown_arrested = "Impossible d'acheter ou de vendre en prison !",
    door_unownable = "Cette porte ne peut être ni achetée ni vendue !",
    door_sold = "Vendu pour %s",
    door_already_owned = "Cette porte appartient déjà à quelqu'un !",
    door_cannot_afford = "Vous n'avez pas les moyens d'acheter cette porte !",
    door_hobo_unable = "Un sans-abri ne peut pas acheter de porte !",
    vehicle_cannot_afford = "Vous n'avez pas les moyens d'acheter ce véhicule !",
    door_bought = "Porte achetée pour %s%s",
    vehicle_bought = "Véhicule acheté pour %s%s",
    door_need_to_own = "Cette porte doit vous appartenir pour %s",
    door_rem_owners_unownable = "Impossible de retirer des propriétaires sur une porte qui ne se vend pas !",
    door_add_owners_unownable = "Impossible d'ajouter des propriétaires sur une porte qui ne se vend pas !",
    rp_addowner_already_owns_door = "%s possède déjà cette porte (ou y est déjà autorisé) !",
    add_owner = "Ajouter un propriétaire",
    remove_owner = "Retirer un propriétaire",
    coown_x = "Devenir copropriétaire (%s)",
    allow_ownership = "Autoriser l'achat",
    disallow_ownership = "Interdire l'achat",
    edit_door_group = "Modifier le groupe de portes",
    door_groups = "Groupes de portes",
    door_group_doesnt_exist = "Ce groupe de portes n'existe pas !",
    door_group_set = "Groupe de portes enregistré.",
    sold_x_doors_for_y = "Vous avez vendu %d portes pour %s%d !",
    sold_x_doors = "Vous avez vendu %d portes pour %s !",
    no_doors_owned = "Vous n'avez aucune porte !",

     
    drugs = "drogue",
    Drugs = "Drogue",
    drug_lab = "Labo de drogue",
    gun_lab = "Labo d'armes",
    any_lab = "un labo",
    gun = "arme",
    microwave = "Micro-ondes",
    food = "nourriture",
    Food = "Nourriture",
    money_printer = "Imprimante à billets",
    tip_jar = "Pot à pourboires",

    sign_this_letter = "Signer cette lettre",
    signed_yours = "Cordialement,",

    money_printer_exploded = "Votre imprimante à billets a explosé !",
    money_printer_overheating = "Votre imprimante à billets surchauffe !",

    contents = "Contenu : ",
    amount = "Quantité : ",

    picking_lock = "Crochetage",

    cannot_pocket_x = "Impossible de mettre ça dans votre poche !",
    cannot_pocket_gravgunned = "Impossible de mettre ça dans votre poche : quelqu'un le tient au pistolet gravitationnel.",
    object_too_heavy = "Cet objet est trop lourd.",
    pocket_full = "Votre poche est pleine !",
    pocket_no_items = "Votre poche est vide.",
    drop_item = "Lâcher l'objet",

    bonus_destroying_entity = "avoir détruit cet objet illégal",

    switched_burst = "Tir en rafale.",
    switched_fully_auto = "Tir automatique.",
    switched_semi_auto = "Tir semi-automatique.",

    keypad_checker_shoot_keypad = "Tirez sur un digicode pour voir ce qu'il commande.",
    keypad_checker_shoot_entity = "Tirez sur un objet pour voir quels digicodes y sont reliés",
    keypad_checker_click_to_clear = "Clic droit pour effacer.",
    keypad_checker_entering_right_pass = "Saisie du bon code",
    keypad_checker_entering_wrong_pass = "Saisie d'un mauvais code",
    keypad_checker_after_right_pass = "après la saisie du bon code",
    keypad_checker_after_wrong_pass = "après la saisie d'un mauvais code",
    keypad_checker_right_pass_entered = "Bon code saisi",
    keypad_checker_wrong_pass_entered = "Mauvais code saisi",
    keypad_checker_controls_x_entities = "Ce digicode commande %d objets",
    keypad_checker_controlled_by_x_keypads = "Cet objet est commandé par %d digicodes",
    keypad_on = "MARCHE",
    keypad_off = "ARRÊT",
    seconds = "secondes",

    persons_weapons = "Armes de %s :",
    returned_persons_weapons = "Armes confisquées rendues à %s.",
    no_weapons_confiscated = "Aucune arme confisquée à %s !",
    no_illegal_weapons = "%s n'avait aucune arme.",
    confiscated_these_weapons = "Armes confisquées :",
    checking_weapons = "Confiscation des armes",

    shipment_antispam_wait = "Patientez avant de sortir une autre cargaison.",
    createshipment = "Créer une cargaison",
    splitshipment = "Diviser cette cargaison",
    shipment_cannot_split = "Impossible de diviser cette cargaison.",

     
    hear_noone = "Personne ne vous entend %s !",
    hear_everyone = "Tout le monde vous entend !",
    hear_certain_persons = "Joueurs qui vous entendent %s : ",

    whisper = "chuchoter",
    yell = "crier",
    broadcast = "[Annonce !]",
    radio = "radio",
    request = "(DEMANDE !)",
    group = "(groupe)",
    demote = "(RÉTROGRADATION)",
    ooc = "HRP",
    radio_x = "Radio %d",

    talk = "parler",
    speak = "parler",

    speak_in_ooc = "parler en HRP",
    perform_your_action = "faire votre action",
    talk_to_your_group = "parler à votre groupe",

    channel_set_to_x = "Canal réglé sur %s !",
    channel = "canal",

     
    disabled = "%s : désactivé ! %s",
    gm_spawnvehicle = "faire apparaître des véhicules",
    gm_spawnsent = "faire apparaître des entités scriptées",
    gm_spawnnpc = "faire apparaître des PNJ",
    see_settings = "Voir les réglages du serveur.",
    limit = "Limite atteinte : %s !",
    have_to_wait = "Patientez encore %d secondes avant d'utiliser %s !",
    must_be_looking_at = "Visez d'abord : %s !",
    incorrect_job = "Votre métier ne permet pas de %s",
    unavailable = "Indisponible : %s",
    unable = "Impossible de %s. %s",
    cant_afford = "Pas assez d'argent pour cet achat (%s)",
    created_x = "%s a créé : %s",
    cleaned_up = "Nettoyage effectué : %s.",
    you_bought_x = "Vous avez acheté %s pour %s%d.",
    you_bought = "Vous avez acheté %s pour %s.",
    you_got_yourself = "Vous obtenez : %s.",
    you_received_x = "Vous recevez %s pour %s.",

    created_first_jailpos = "Première cellule de prison créée !",
    added_jailpos = "Une cellule de prison de plus !",
    reset_add_jailpos = "Toutes les cellules ont été retirées, une nouvelle est posée ici.",
    created_spawnpos = "Point d'apparition ajouté pour %s.",
    updated_spawnpos = "Tous les points d'apparition de %s ont été retirés, un nouveau est posé ici.",
    remove_spawnpos = "Tous les points d'apparition de %s ont été retirés.",
    do_not_own_ent = "Cet objet ne vous appartient pas !",
    cannot_drop_weapon = "Impossible de lâcher cette arme !",
    job_switch = "Échange de métiers réussi !",
    job_switch_question = "Échanger de métier avec %s ?",
    job_switch_requested = "Demande d'échange de métier envoyée.",
    switch_jobs = "échanger de métier",

    cooks_only = "Réservé aux cuisiniers.",

     
    unknown = "Inconnu",
    arguments = "arguments",
    no_one = "personne",
    door = "porte",
    vehicle = "véhicule",
    door_or_vehicle = "porte ou véhicule",
    driver = "Conducteur : %s",
    name = "Nom : %s",
    locked = "Verrouillé.",
    unlocked = "Déverrouillé.",
    player_doesnt_exist = "Ce joueur n'existe pas.",
    job_doesnt_exist = "Ce métier n'existe pas !",
    must_be_alive_to_do_x = "Vous devez être en vie pour %s.",
    banned_or_demoted = "Banni ou rétrogradé",
    wait_with_that = "Patientez un peu.",
    could_not_find = "Introuvable : %s",
    f3tovote = "Appuyez sur {touche:gm_showspare1} pour voter",
    listen_up = "Écoutez bien :",
    nlr = "Règle de la nouvelle vie : pas de vengeance après une mort ou une arrestation.",
    reset_settings = "Tous les réglages ont été remis à zéro !",
    must_be_x = "Vous devez être %s pour %s.",
    agenda = "programme",
    agenda_updated = "Le programme a été mis à jour",
    job_set = "%s a pris le métier « %s »",
    demote_vote = "rétrograder",
    demoted = "%s a été rétrogradé",
    demoted_not = "%s n'a pas été rétrogradé",
    demote_vote_started = "%s a lancé un vote pour rétrograder %s",
    demote_vote_text = "Rétrogradation demandée :\n%s",
    cant_demote_self = "Vous ne pouvez pas vous rétrograder vous-même.",
    i_want_to_demote_you = "Je veux vous faire rétrograder. Motif : %s",
    tried_to_avoid_demotion = "Vous avez tenté d'échapper à la rétrogradation : c'est raté, vous êtes rétrogradé.",
    lockdown_started = "Le maire a décrété le couvre-feu, rentrez chez vous !",
    lockdown_ended = "Le couvre-feu est terminé",
    gunlicense_requested = "%s a demandé un permis d'arme à %s",
    gunlicense_granted = "%s a accordé un permis d'arme à %s",
    gunlicense_denied = "%s a refusé un permis d'arme à %s",
    gunlicense_question_text = "Accorder un permis d'arme à %s ?",
    gunlicense_remove_vote_text = "%s a lancé un vote pour retirer le permis d'arme de %s",
    gunlicense_remove_vote_text2 = "Retrait du permis d'arme :\n%s",
    gunlicense_removed = "Le permis de %s a été retiré !",
    gunlicense_not_removed = "Le permis de %s n'a pas été retiré !",
    vote_specify_reason = "Indiquez un motif !",
    vote_started = "Le vote est lancé",
    vote_alone = "Vous gagnez le vote, vous êtes seul sur le serveur.",
    you_cannot_vote = "Vous ne pouvez pas voter !",
    x_cancelled_vote = "%s a annulé le dernier vote.",
    cant_cancel_vote = "Aucun vote à annuler !",
    jail_punishment = "Sanction pour déconnexion ! Prison : %d secondes.",
    admin_only = "Réservé aux admins !",
    chief_or = "Chef ou ",
    frozen = "Gelé.",
    recipient = "destinataire",
    forbidden_name = "Nom interdit.",
    illegal_characters = "Caractères interdits.",
    too_long = "Trop long.",
    too_short = "Trop court.",

    dead_in_jail = "Vous restez mort jusqu'à la fin de votre peine !",
    died_in_jail = "%s est mort en prison !",

    credits_for = "CRÉDITS DE %s\n",
    credits_see_console = "Crédits affichés dans la console.",

    rp_getvehicles = "Véhicules disponibles pour les véhicules personnalisés :",

    data_not_loaded_one = "Vos données ne sont pas encore chargées, patientez.",
    data_not_loaded_two = "Si ça dure, reconnectez-vous ou contactez un admin.",

    cant_spawn_weapons = "Vous ne pouvez pas faire apparaître d'armes.",
    drive_disabled = "Conduite désactivée pour le moment.",
    property_disabled = "Propriétés désactivées pour le moment.",

    not_allowed_to_purchase = "Vous n'avez pas le droit d'acheter cet article.",

    rp_teamban_hint = "rp_teamban [nom ou ID du joueur] [nom ou ID du métier] : interdit un métier à un joueur.",
    rp_teamunban_hint = "rp_teamunban [nom ou ID du joueur] [nom ou ID du métier] : rend l'accès à un métier.",
    x_teambanned_y_for_z = "%s a interdit à %s le métier %s pendant %s minutes.",
    x_teamunbanned_y = "%s a rendu à %s l'accès au métier %s.",

    you_set_x_salary_to_y = "Salaire de %s réglé à %s%d.",
    x_set_your_salary_to_y = "%s a réglé votre salaire à %s%d.",
    you_set_x_money_to_y = "Argent de %s réglé à %s%d.",
    x_set_your_money_to_y = "%s a réglé votre argent à %s%d.",

    you_set_x_salary = "Salaire de %s réglé à %s.",
    x_set_your_salary = "%s a réglé votre salaire à %s.",
    you_set_x_money = "Argent de %s réglé à %s.",
    x_set_your_money = "%s a réglé votre argent à %s.",
    you_set_x_name = "Nom de %s changé en %s",
    x_set_your_name = "%s a changé votre nom en %s",

    someone_stole_steam_name = "Quelqu'un utilise déjà votre nom Steam comme nom RP, on a ajouté un « 1 » à votre nom.",
    already_taken = "Déjà pris.",

    job_doesnt_require_vote_currently = "Ce métier ne demande pas de vote pour le moment !",

    x_made_you_a_y = "%s vous a nommé %s !",

    cmd_cant_be_run_server_console = "Cette commande ne peut pas être lancée depuis la console du serveur.",

     
    lottery_started = "Une loterie commence ! Participer pour %s%d ?",
    lottery_has_started = "Une loterie commence ! Participer pour %s ?",
    lottery_entered = "Vous participez à la loterie pour %s",
    lottery_not_entered = "%s ne participe pas à la loterie",
    lottery_noone_entered = "Personne n'a participé à la loterie",
    lottery_won = "%s gagne la loterie et remporte %s !",
    lottery = "loterie",
    lottery_please_specify_an_entry_cost = "Indiquez un prix d'entrée (%s à %s)",
    too_few_players_for_lottery = "Pas assez de joueurs pour une loterie, il en faut au moins %d",
    lottery_ongoing = "Une loterie est déjà en cours",

     
    custom_animation = "Animation personnalisée !",
    bow = "Saluer",
    sexy_dance = "Danse sexy",
    follow_me = "Suivez-moi !",
    laugh = "Rire",
    lion_pose = "Pose du lion",
    nonverbal_no = "Non de la tête",
    thumbs_up = "Pouce levé",
    wave = "Faire coucou",
    dance = "Danser",

     
    starving = "Vous mourez de faim !",

     
    afk_mode = "Mode absent",
    unable_afk_spam_prevention = "Patientez avant de repasser absent.",
    salary_frozen = "Votre salaire est suspendu.",
    salary_restored = "Bon retour, votre salaire reprend.",
    no_auto_demote = "Vous ne serez pas rétrogradé automatiquement.",
    youre_afk_demoted = "Vous avez été rétrogradé pour une trop longue absence. La prochaine fois, tapez /afk.",
    hes_afk_demoted = "%s a été rétrogradé pour une trop longue absence.",
    afk_cmd_to_exit = "Tapez /afk pour quitter le mode absent.",
    player_now_afk = "%s est absent.",
    player_no_longer_afk = "%s est de retour.",

     
    hit = "contrat",
    hitman = "Tueur à gages",
    current_hit = "Contrat : %s",
    cannot_request_hit = "Impossible de demander un contrat ! %s",
    hitmenu_request = "Demander",
    player_not_hitman = "Ce joueur n'est pas tueur à gages !",
    distance_too_big = "Trop loin.",
    hitman_no_suicide = "Le tueur à gages ne se tuera pas lui-même.",
    hitman_no_self_order = "Un tueur à gages ne peut pas se commander un contrat.",
    hitman_already_has_hit = "Le tueur à gages a déjà un contrat en cours.",
    price_too_low = "Prix trop bas !",
    hit_target_recently_killed_by_hit = "La cible a déjà été tuée récemment par contrat,",
    customer_recently_bought_hit = "Ce client a déjà demandé un contrat récemment.",
    accept_hit_question = "Accepter le contrat de %s\nsur %s pour %s%d ?",
    accept_hit_request = "Accepter le contrat de %s\nsur %s pour %s ?",
    hit_requested = "Contrat demandé !",
    hit_aborted = "Contrat annulé ! %s",
    hit_accepted = "Contrat accepté !",
    hit_declined = "Le tueur à gages a refusé le contrat !",
    hitman_left_server = "Le tueur à gages a quitté le serveur !",
    customer_left_server = "Le client a quitté le serveur !",
    target_left_server = "La cible a quitté le serveur !",
    hit_price_set_to_x = "Prix du contrat : %s%d.",
    hit_price_set = "Prix du contrat : %s.",
    hit_complete = "Contrat rempli par %s !",
    hitman_died = "Le tueur à gages est mort !",
    target_died = "La cible est morte !",
    hitman_arrested = "Le tueur à gages a été arrêté !",
    hitman_changed_team = "Le tueur à gages a changé de métier !",
    x_had_hit_ordered_by_y = "%s avait un contrat en cours commandé par %s",
    place_a_hit = "passer un contrat !",
    hit_cancel = "annulation du contrat !",
    hit_cancelled = "Le contrat a été annulé !",
    no_active_hit = "Vous n'avez aucun contrat en cours !",

     
    hobos_no_rights = "Les sans-abri n'ont pas le droit de vote !",
    gangsters_cant_vote_for_government = "Les gangsters ne votent pas pour les postes du gouvernement !",
    government_cant_vote_for_gangsters = "Les membres du gouvernement ne votent pas pour les gangsters !",

     
    vote = "Vote",
    time = "Temps : %d",
    yes = "Oui",
    no = "Non",
    ok = "D'accord",
    cancel = "Annuler",
    add = "Ajouter",
    remove = "Retirer",
    none = "Aucun",

    x_options = "Options : %s",
    sell_x = "Vendre : %s",
    set_x_title = "Nommer : %s",
    set_x_title_long = "Donner un titre à l'objet visé (%s).",
    jobs = "Métiers",
    buy_x = "Acheter : %s",

     
    ammo = "munitions",
    weapon_ = "arme",
    no_extra_weapons = "Ce métier n'a pas d'arme en plus.",
    become_job = "Prendre ce métier",
    create_vote_for_job = "Lancer un vote",
    shipment = "cargaison",
    Shipments = "Cargaisons",
    shipments = "cargaisons",
    F4guns = "Armes",
    F4entities = "Divers",
    F4ammo = "Munitions",
    F4vehicles = "Véhicules",

    give_money = "Donner de l'argent au joueur visé",
    drop_money = "Lâcher de l'argent",
    change_name = "Changer votre nom RP",
    go_to_sleep = "Dormir ou se réveiller",
    drop_weapon = "Lâcher l'arme en main",
    buy_health = "Acheter de la santé (%s)",
    request_gunlicense = "Demander un permis d'arme",
    demote_player_menu = "Rétrograder un joueur",

    searchwarrantbutton = "Lancer un avis de recherche",
    unwarrantbutton = "Lever un avis de recherche",
    noone_available = "Personne de disponible",
    request_warrant = "Demander un mandat de perquisition",
    make_wanted = "Lancer un avis de recherche",
    make_unwanted = "Lever un avis de recherche",
    set_jailpos = "Définir la cellule de prison",
    add_jailpos = "Ajouter une cellule de prison",

    set_custom_job = "Choisir un métier personnalisé (Entrée pour valider)",

    set_agenda = "Écrire le programme (Entrée pour valider)",

    initiate_lockdown = "Décréter le couvre-feu",
    stop_lockdown = "Lever le couvre-feu",
    start_lottery = "Lancer une loterie",
    give_license_lookingat = "Donner un permis d'arme à <lookingat>",

    laws_of_the_land = "LOIS DE LA VILLE",
    law_added = "Loi ajoutée.",
    law_removed = "Loi retirée.",
    law_reset = "Lois remises à zéro.",
    law_too_short = "Loi trop courte.",
    laws_full = "Il n'y a plus de place pour une nouvelle loi.",
    default_law_change_denied = "Vous ne pouvez pas modifier les lois de base.",

    job_name = "Nom : ",
    job_description = "Description : ",
    job_weapons = "Armes : ",

    buy_a = "Acheter %s : %s",

    license_tab = [[Armes sans permis

    Cochez les armes qu'on peut obtenir SANS permis !
    ]],
    license_tab_other_weapons = "Autres armes :",
}

 
 
 
 
local TOUCHES_ORIGINE = { ["+reload"] = "R", gm_showteam = "F2", gm_showspare1 = "F3" }

local function remplir(texte)
    if MRP and MRP.Keys and MRP.Keys.Fill then texte = MRP.Keys.Fill(texte) end

    return (string.gsub(texte, "{touche:([^}]+)}", function(b) return TOUCHES_ORIGINE[b] or b end))
end

for cle, texte in pairs(fr) do
    DarkRP.addPhrase("en", cle, remplir(texte))
end

if CLIENT then
    local function reposer()
        if not (MRP and MRP.Keys and MRP.Keys.Fill) then return end

        for cle, texte in pairs(fr) do
            if string.find(texte, "{touche:", 1, true) then DarkRP.addPhrase("en", cle, remplir(texte)) end
        end
    end

    hook.Add("InitPostEntity", "MRP.DarkRPTouches", function() reposer() end)
     
    timer.Create("MRP.DarkRPTouches", 60, 0, reposer)
end

