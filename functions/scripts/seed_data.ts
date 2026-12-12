// Vignette vidéo = vraie image extraite du clip (scripts/seed_assets), envoyée sur Storage par le seed.
export type SeedMedia =
  | { type: 'photo'; url: string }
  | { type: 'video'; url: string; durationMs: number; thumbnailAsset: string };

// Dossier des vignettes, relatif à functions/ (cwd de npm run seed et npm test).
export const SEED_ASSETS_DIR = 'scripts/seed_assets';

type SeedSpot = {
  id: string;
  title: string;
  description: string;
  category: string;
  address: string;
  lat: number;
  lng: number;
  authorId: string;
  tags: string[];
  media: SeedMedia[];
  reviewers: number;
  // Nombre d'utilisateurs qui ont mis le spot en favori (0 si absent).
  favorites?: number;
};

// Clips libres : MDN en CC0, Big Buck Bunny en CC-BY (Blender Foundation) ; durées mesurées avec ffprobe.
const MDN = 'https://interactive-examples.mdn.mozilla.net/media/cc0-videos';
const BBB = 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4';
const photo = (id: number): SeedMedia => ({
  type: 'photo',
  url: `https://picsum.photos/id/${id}/1600/1200`,
});
const video = (url: string, durationMs: number, thumbnailAsset: string): SeedMedia => ({
  type: 'video',
  url,
  durationMs,
  thumbnailAsset,
});

const baseUsers = [
  { id: 'seed-user-1', displayName: 'Camille Durand', bio: 'Chasseuse de cafés et de coins calmes à Paris.' },
  { id: 'seed-user-2', displayName: 'Yanis Benali', bio: 'Photographe amateur, toujours en quête du meilleur point de vue.' },
  { id: 'seed-user-3', displayName: 'Léa Martin', bio: 'Street art, balades et bonnes tables.' },
];

const firstNames = ['Hugo', 'Inès', 'Louis', 'Chloé', 'Nathan', 'Manon', 'Jules', 'Sarah', 'Adam', 'Emma', 'Théo', 'Jade', 'Lucas', 'Zoé', 'Noah', 'Lina', 'Ethan', 'Alice', 'Maël', 'Clara', 'Tom'];
const lastNames = ['Bernard', 'Petit', 'Robert', 'Richard', 'Moreau', 'Simon', 'Laurent', 'Lefebvre', 'Michel', 'Garcia', 'David', 'Bertrand', 'Roux', 'Vincent', 'Fournier', 'Morel', 'Girard', 'André', 'Mercier', 'Dupont', 'Lambert'];
const bios = [
  'Curieux de tout, toujours prêt pour une nouvelle adresse.',
  'J’explore Paris à vélo, un spot à la fois.',
  'Amateur de bons plans et de lumière dorée.',
  'Je partage mes coups de cœur du quartier.',
  'Café allongé, carnet de notes et balades.',
  'Toujours à la recherche d’un coin tranquille.',
  'Photo, street art et brunchs du dimanche.',
];

// Profils générés seed-user-4 à seed-user-24, déterministes.
const generatedUsers = firstNames.map((first, i) => ({
  id: `seed-user-${i + 4}`,
  displayName: `${first} ${lastNames[(i * 5 + 3) % lastNames.length]}`,
  bio: bios[i % bios.length],
}));

export const users = [...baseUsers, ...generatedUsers];

export const seedSpots: SeedSpot[] = [
  {
    id: 'seed-spot-1',
    title: 'Café de Flore',
    description: 'Terrasse mythique de Saint-Germain-des-Prés. Idéal pour un café crème en observant la vie du quartier.',
    category: 'cafe',
    address: '172 Boulevard Saint-Germain, 75006 Paris',
    lat: 48.8541,
    lng: 2.3326,
    authorId: 'seed-user-1',
    tags: ['terrasse', 'historique', 'café'],
    media: [photo(1060), photo(1080)],
    reviewers: 23,
  },
  {
    id: 'seed-spot-2',
    title: 'Parvis du Sacré-Cœur',
    description: 'Vue panoramique sur tout Paris, magnifique au coucher du soleil. Venez tôt pour éviter la foule.',
    category: 'viewpoint',
    address: 'Parvis du Sacré-Cœur, 35 Rue du Chevalier de la Barre, 75018 Paris',
    lat: 48.8867,
    lng: 2.3431,
    authorId: 'seed-user-2',
    tags: ['panorama', 'coucher de soleil'],
    media: [video(`${MDN}/flower.mp4`, 5055, 'flower.jpg'), photo(1043)],
    reviewers: 6,
  },
  {
    id: 'seed-spot-3',
    title: 'Fresques de la rue Dénoyez',
    description: 'Une rue entière couverte de fresques qui changent sans cesse. Un musée à ciel ouvert à Belleville.',
    category: 'streetArt',
    address: 'Rue Dénoyez, 75020 Paris',
    lat: 48.8723,
    lng: 2.3809,
    authorId: 'seed-user-3',
    tags: ['fresques', 'belleville', 'gratuit'],
    media: [photo(1035), photo(1039), video(`${MDN}/friday.mp4`, 6166, 'friday.jpg')],
    reviewers: 8,
  },
  {
    id: 'seed-spot-4',
    title: 'Chez Janou',
    description: 'Bistrot provençal réputé pour sa mousse au chocolat à volonté. Réservation conseillée le week-end.',
    category: 'restaurant',
    address: '2 Rue Roger Verlomme, 75003 Paris',
    lat: 48.8559,
    lng: 2.3656,
    authorId: 'seed-user-2',
    tags: ['bistrot', 'provençal', 'dessert'],
    media: [photo(1062)],
    reviewers: 5,
  },
  {
    id: 'seed-spot-5',
    title: 'Parc des Buttes-Chaumont',
    description: 'Collines, lac et petit temple perché : le parc le plus vallonné de Paris, parfait pour un pique-nique.',
    category: 'park',
    address: 'Rue Botzaris, 75019 Paris',
    lat: 48.8809,
    lng: 2.3828,
    authorId: 'seed-user-3',
    tags: ['pique-nique', 'nature', 'lac'],
    media: [video(BBB, 10000, 'big-buck-bunny.jpg'), photo(1018)],
    reviewers: 8,
  },
  {
    id: 'seed-spot-6',
    title: 'Passerelle Léopold-Sédar-Senghor',
    description: 'Passerelle piétonne sur la Seine face au musée d’Orsay, très agréable pour flâner en fin de journée.',
    category: 'other',
    address: 'Passerelle Léopold-Sédar-Senghor, 75007 Paris',
    lat: 48.8613,
    lng: 2.3237,
    authorId: 'seed-user-1',
    tags: ['seine', 'balade'],
    media: [photo(1067), photo(1070)],
    reviewers: 3,
  },
  // Cinq spots à la même adresse (un marché couvert) : sur la carte, un seul groupe que
  // zoomer ne sépare pas. Le toucher ouvre leur liste (tri « Plus récents » / « Plus aimés »,
  // recherche à partir de 5 spots). Favoris différents pour voir le tri.
  ...sameAddressSpots(),
];

function sameAddressSpots(): SeedSpot[] {
  const place = {
    address: '39 Rue de Bretagne, 75003 Paris',
    lat: 48.8627,
    lng: 2.3622,
  };
  return [
    {
      id: 'seed-spot-7',
      title: 'Stand de couscous du marché',
      description: 'Couscous généreux servi au comptoir, au cœur du marché couvert. Peu de places assises : venir avant midi.',
      category: 'restaurant',
      authorId: 'seed-user-3',
      tags: ['marché', 'couscous', 'midi'],
      media: [photo(292)],
      reviewers: 4,
      favorites: 9,
      ...place,
    },
    {
      id: 'seed-spot-8',
      title: 'Comptoir à café du marché',
      description: 'Petit comptoir de torréfacteur à l’entrée du marché : expresso, filtre et grains à emporter.',
      category: 'cafe',
      authorId: 'seed-user-1',
      tags: ['marché', 'café', 'torréfaction'],
      media: [photo(425)],
      reviewers: 2,
      favorites: 3,
      ...place,
    },
    {
      id: 'seed-spot-9',
      title: 'Bentos du marché couvert',
      description: 'Bentos préparés devant vous, à manger sur les tables communes du marché.',
      category: 'restaurant',
      authorId: 'seed-user-2',
      tags: ['marché', 'japonais', 'à emporter'],
      media: [photo(493)],
      reviewers: 5,
      favorites: 14,
      ...place,
    },
    {
      id: 'seed-spot-10',
      title: 'Primeur bio du marché',
      description: 'Fruits et légumes de saison de petits producteurs, avec de bons conseils.',
      category: 'other',
      authorId: 'seed-user-3',
      tags: ['marché', 'bio', 'producteurs'],
      media: [photo(1080)],
      reviewers: 1,
      favorites: 1,
      ...place,
    },
    {
      id: 'seed-spot-11',
      title: 'Tables couvertes du marché',
      description: 'Les grandes tables en bois sous la verrière : un coin abrité pour déjeuner avec ce qu’on a acheté.',
      category: 'other',
      authorId: 'seed-user-1',
      tags: ['marché', 'pique-nique', 'abrité'],
      media: [photo(1084)],
      reviewers: 0,
      ...place,
    },
  ];
}

const reviewTextPool = [
  'Super endroit, je recommande vivement !',
  'Un peu cher mais ça vaut le détour.',
  'Très agréable en fin de journée.',
  'Y étais ce week-end, il y avait beaucoup de monde.',
  'Parfait pour une sortie entre amis.',
  'Belle découverte, merci pour le partage !',
  'Les photos ne rendent pas justice au lieu.',
  'Je reviendrai sans hésiter.',
  'Calme en semaine, plus animé le samedi.',
  'Accueil sympathique et cadre soigné.',
  'Un incontournable du quartier.',
  'Venez tôt si vous voulez avoir de la place.',
];

const replyTextPool = [
  'Merci pour ton retour !',
  'Content que ça t’ait plu.',
  'Bien vu, je note pour la prochaine fois.',
  'Pareil pour moi, j’y retourne bientôt.',
  'Merci, ça fait plaisir à lire.',
  'Bonne idée, à tester en semaine alors.',
];

type SeedReview = { uid: string; rating: number; text: string };
type SeedReply = { id: string; reviewUid: string; authorId: string; text: string };

export function buildSeedReviews(
  spot: SeedSpot,
  spotIndex: number,
  userIds: string[],
): { reviews: SeedReview[]; replies: SeedReply[] } {
  const reviewerIds = userIds.filter((id) => id !== spot.authorId).slice(0, spot.reviewers);
  const reviews = reviewerIds.map((uid, r) => ({
    uid,
    rating: 3 + ((spotIndex + r) % 3),
    // Un avis sur trois sans message.
    text: r % 3 === 2 ? '' : reviewTextPool[(spotIndex + r) % reviewTextPool.length],
  }));

  // Réponses sous les 2 premiers avis avec message : l'auteur du spot, puis un autre utilisateur.
  const withText = reviews.filter((r) => r.text !== '').slice(0, 2);
  const otherId = userIds.find((id) => id !== spot.authorId && !withText.some((r) => r.uid === id))!;
  const repliers = [spot.authorId, otherId];
  const count = spotIndex % 2 === 0 ? 2 : 1;
  const replies = withText.slice(0, count).map((review, n) => ({
    id: `seed-reply-${spotIndex + 1}-${n + 1}`,
    reviewUid: review.uid,
    authorId: repliers[n],
    text: replyTextPool[(spotIndex + n) % replyTextPool.length],
  }));
  return { reviews, replies };
}

// Utilisateurs qui ont mis le spot en favori : jamais son auteur, pris en fin de liste
// (les premiers sont les auteurs des avis).
export function buildSeedFavorites(spot: SeedSpot, userIds: string[]): string[] {
  const count = spot.favorites ?? 0;
  if (count === 0) return [];
  return userIds.filter((id) => id !== spot.authorId).slice(-count);
}

export const BASE_DATE = Date.UTC(2026, 9, 1, 10, 0, 0);
export const HOUR_MS = 3_600_000;
