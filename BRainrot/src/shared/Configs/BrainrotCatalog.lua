local BrainrotCatalog = {}

-- Custom spawn rates for our game
BrainrotCatalog.RarityWeights = {
	Common = 55,
	Rare = 25,
	Epic = 12,
	Legendary = 5,
	Mythic = 2,
	["Brainrot God"] = 0.8,
	Secret = 0.15,
	OG = 0.05,
}

BrainrotCatalog.RarityOrder = { "Common", "Rare", "Epic", "Legendary", "Mythic", "Brainrot God", "Secret", "OG" }

BrainrotCatalog.RarityColors = {
	Common = Color3.fromRGB(180, 140, 100),      -- Brown
	Rare = Color3.fromRGB(0, 150, 255),           -- Blue
	Epic = Color3.fromRGB(170, 0, 255),           -- Purple
	Legendary = Color3.fromRGB(255, 200, 0),      -- Yellow
	Mythic = Color3.fromRGB(255, 100, 0),         -- Orange
	["Brainrot God"] = Color3.fromRGB(255, 100, 180), -- Pink
	Secret = Color3.fromRGB(0, 255, 200),         -- Rainbow/Teal
	OG = Color3.fromRGB(255, 215, 0),             -- Gold Star
}

BrainrotCatalog.Brainrots = {
	------------------------------------------------------------
	-- COMMON (11 brainrots) | Income: $1-$14/s
	------------------------------------------------------------
	{ name = "Noobini Pizzanini", rarity = "Common", baseIncome = 1, description = "A noob with a pizza dream" },
	{ name = "Lirilì Larilà", rarity = "Common", baseIncome = 2, description = "Singing nonsense all day" },
	{ name = "Tim Cheese", rarity = "Common", baseIncome = 3, description = "Cheesy in every way" },
	{ name = "Fluriflura", rarity = "Common", baseIncome = 4, description = "Fluttery and confused" },
	{ name = "Talpa Di Fero", rarity = "Common", baseIncome = 5, description = "Iron mole vibes" },
	{ name = "Noobini Santanini", rarity = "Common", baseIncome = 6, description = "Holy noob energy" },
	{ name = "Svinina Bombardino", rarity = "Common", baseIncome = 7, description = "Pork bomber extraordinaire" },
	{ name = "Raccooni Jandelini", rarity = "Common", baseIncome = 8, description = "Sneaky raccoon energy" },
	{ name = "Pipi Kiwi", rarity = "Common", baseIncome = 10, description = "Small but fruity" },
	{ name = "Tartaragno", rarity = "Common", baseIncome = 12, description = "Slow and steady" },
	{ name = "Pipi Corni", rarity = "Common", baseIncome = 14, description = "Horned little guy" },

	------------------------------------------------------------
	-- RARE (10 brainrots) | Income: $15-$75/s
	------------------------------------------------------------
	{ name = "Trippi Troppi", rarity = "Rare", baseIncome = 15, description = "Trippin' through life" },
	{ name = "Gangster Footera", rarity = "Rare", baseIncome = 20, description = "Kicking it gangster style" },
	{ name = "Bandito Bobritto", rarity = "Rare", baseIncome = 25, description = "Bob the bandit" },
	{ name = "Boneca Ambalabu", rarity = "Rare", baseIncome = 30, description = "Mysterious doll energy" },
	{ name = "Cacto Hipopotamo", rarity = "Rare", baseIncome = 35, description = "Prickly hippo hybrid" },
	{ name = "Ta Ta Ta Ta Sahur", rarity = "Rare", baseIncome = 40, description = "Sahur beats dropping" },
	{ name = "Tric Trac Baraboom", rarity = "Rare", baseIncome = 50, description = "Boom goes the trick" },
	{ name = "Frogo Elfo", rarity = "Rare", baseIncome = 55, description = "Elven frog magic" },
	{ name = "Pipi Avocado", rarity = "Rare", baseIncome = 65, description = "Creamy green goodness" },
	{ name = "Pinealotto Fruttarino", rarity = "Rare", baseIncome = 75, description = "Fruity pineapple lottery" },

	------------------------------------------------------------
	-- EPIC (20 brainrots) | Income: $75-$325/s
	------------------------------------------------------------
	{ name = "Cappuccino Assassino", rarity = "Epic", baseIncome = 75, description = "Deadly coffee vibes" },
	{ name = "Bandito Axolito", rarity = "Epic", baseIncome = 85, description = "Axolotl outlaw" },
	{ name = "Brr Brr Patapim", rarity = "Epic", baseIncome = 95, description = "Cold beats" },
	{ name = "Avocadini Antilopini", rarity = "Epic", baseIncome = 105, description = "Avocado antelope fusion" },
	{ name = "Trulimero Trulicina", rarity = "Epic", baseIncome = 115, description = "True cinema" },
	{ name = "Bambini Crostini", rarity = "Epic", baseIncome = 125, description = "Crispy baby toast" },
	{ name = "Malame Amarele", rarity = "Epic", baseIncome = 135, description = "Yellow sickness" },
	{ name = "Bananita Dolphinita", rarity = "Epic", baseIncome = 150, description = "Banana dolphin splash" },
	{ name = "Perochello Lemonchello", rarity = "Epic", baseIncome = 165, description = "Lemony parrot vibes" },
	{ name = "Brri Brri Bicus Dicus Bombicus", rarity = "Epic", baseIncome = 180, description = "Maximum brainrot achieved" },
	{ name = "Avocadini Guffo", rarity = "Epic", baseIncome = 190, description = "Owl avocado wisdom" },
	{ name = "Ti Ti Ti Sahur", rarity = "Epic", baseIncome = 200, description = "Sahur rhythm dropping" },
	{ name = "Mangolini Parrocini", rarity = "Epic", baseIncome = 210, description = "Mango parrot party" },
	{ name = "Frogato Pirato", rarity = "Epic", baseIncome = 225, description = "Pirate frog on deck" },
	{ name = "Salamino Penguino", rarity = "Epic", baseIncome = 240, description = "Salami penguin waddle" },
	{ name = "Doi Doi Do", rarity = "Epic", baseIncome = 255, description = "Doi doi doing things" },
	{ name = "Penguin Tree", rarity = "Epic", baseIncome = 270, description = "Nature's strangest hybrid" },
	{ name = "Wombo Rollo", rarity = "Epic", baseIncome = 285, description = "Combo rolling nonstop" },
	{ name = "Penguino Cocosino", rarity = "Epic", baseIncome = 300, description = "Coconut penguin paradise" },
	{ name = "Mummio Rappitto", rarity = "Epic", baseIncome = 325, description = "Rapping mummy bars" },

	------------------------------------------------------------
	-- LEGENDARY (23 brainrots) | Income: $300-$1,800/s
	------------------------------------------------------------
	{ name = "Chimpanzini Bananini", rarity = "Legendary", baseIncome = 300, description = "Banana chimp king" },
	{ name = "Tirilikalika Tirilikalako", rarity = "Legendary", baseIncome = 350, description = "Tongue twister champion" },
	{ name = "Ballerina Cappuccina", rarity = "Legendary", baseIncome = 400, description = "Dancing coffee queen" },
	{ name = "Burbaloni Loliloli", rarity = "Legendary", baseIncome = 450, description = "Bubbly lollipop energy" },
	{ name = "Chef Crabracadabra", rarity = "Legendary", baseIncome = 500, description = "Magic crab chef" },
	{ name = "Lionel Cactuseli", rarity = "Legendary", baseIncome = 550, description = "Prickly lion legend" },
	{ name = "Glorbo Fruttodrillo", rarity = "Legendary", baseIncome = 600, description = "Fruit gorilla glory" },
	{ name = "Quivoli Ameleoni", rarity = "Legendary", baseIncome = 650, description = "Chameleon shifter" },
	{ name = "Blueberrinni Octopusini", rarity = "Legendary", baseIncome = 700, description = "Eight-armed berry" },
	{ name = "Caramello Filtrello", rarity = "Legendary", baseIncome = 750, description = "Sweet filter vibes" },
	{ name = "Pipi Potato", rarity = "Legendary", baseIncome = 800, description = "The legendary spud" },
	{ name = "Strawberrelli Flamingelli", rarity = "Legendary", baseIncome = 850, description = "Pink berry bird" },
	{ name = "Cocosini Mama", rarity = "Legendary", baseIncome = 900, description = "Mama coconut boss" },
	{ name = "Pandaccini Bananini", rarity = "Legendary", baseIncome = 950, description = "Panda banana combo" },
	{ name = "Quackula", rarity = "Legendary", baseIncome = 1000, description = "Vampire duck terror" },
	{ name = "Pi Pi Watermelon", rarity = "Legendary", baseIncome = 1050, description = "Juicy melon energy" },
	{ name = "Signore Carapace", rarity = "Legendary", baseIncome = 1100, description = "Shell lord supreme" },
	{ name = "Sigma Boy", rarity = "Legendary", baseIncome = 1200, description = "On that grindset" },
	{ name = "Chocco Bunny", rarity = "Legendary", baseIncome = 1300, description = "Chocolate rabbit sweetness" },
	{ name = "Puffaball", rarity = "Legendary", baseIncome = 1400, description = "Round and puffy" },
	{ name = "Sigma Girl", rarity = "Legendary", baseIncome = 1500, description = "Female grindset activated" },
	{ name = "Sealo Regalo", rarity = "Legendary", baseIncome = 1650, description = "Gift seal delivers" },
	{ name = "Buho de Fuego", rarity = "Legendary", baseIncome = 1800, description = "Fire owl blazing" },

	------------------------------------------------------------
	-- MYTHIC (34 brainrots) | Income: $1,900-$17,200/s
	------------------------------------------------------------
	{ name = "Frigo Camelo", rarity = "Mythic", baseIncome = 1900, description = "Fridge camel hybrid" },
	{ name = "Orangutini Ananassini", rarity = "Mythic", baseIncome = 2100, description = "Pineapple orangutan fusion" },
	{ name = "Rhino Toasterino", rarity = "Mythic", baseIncome = 2300, description = "Toasting rhino power" },
	{ name = "Bombardiro Crocodilo", rarity = "Mythic", baseIncome = 2500, description = "Bombing croc chaos" },
	{ name = "Spioniro Golubiro", rarity = "Mythic", baseIncome = 2700, description = "Spy pigeon intel" },
	{ name = "Bombombini Gusini", rarity = "Mythic", baseIncome = 2900, description = "Goose bomber strikes" },
	{ name = "Zibra Zubra Zibralini", rarity = "Mythic", baseIncome = 3200, description = "Triple stripe madness" },
	{ name = "Tigrilini Watermelini", rarity = "Mythic", baseIncome = 3500, description = "Watermelon tiger feast" },
	{ name = "Avocadorilla", rarity = "Mythic", baseIncome = 3800, description = "Green gorilla smash" },
	{ name = "Mythic Lucky Block", rarity = "Mythic", baseIncome = 4100, description = "Lucky mythic surprise" },
	{ name = "Cavallo Virtuoso", rarity = "Mythic", baseIncome = 4400, description = "Virtuoso horse maestro" },
	{ name = "Gorillo Subwoofero", rarity = "Mythic", baseIncome = 5000, description = "Bass gorilla drops" },
	{ name = "Gorillo Watermelondrillo", rarity = "Mythic", baseIncome = 5000, description = "Melon gorilla madness" },
	{ name = "Stoppo Luminino", rarity = "Mythic", baseIncome = 5300, description = "Stop light glow" },
	{ name = "Ganganzelli Trulala", rarity = "Mythic", baseIncome = 5600, description = "Gangster trulala vibes" },
	{ name = "Lerulerulerule", rarity = "Mythic", baseIncome = 5900, description = "Rule after rule" },
	{ name = "Tob Tobi Tobi", rarity = "Mythic", baseIncome = 6200, description = "Triple Tobi energy" },
	{ name = "Te Te Te Sahur", rarity = "Mythic", baseIncome = 6500, description = "Sahur tea time" },
	{ name = "Rhino Helicopterino", rarity = "Mythic", baseIncome = 7000, description = "Flying rhino chopper" },
	{ name = "Magi Ribbitini", rarity = "Mythic", baseIncome = 7500, description = "Magic frog wizard" },
	{ name = "Tracoducotulu Delapeladustuz", rarity = "Mythic", baseIncome = 8000, description = "Unpronounceable legend" },
	{ name = "Jingle Jingle Sahur", rarity = "Mythic", baseIncome = 8500, description = "Holiday sahur bells" },
	{ name = "Los Noobinis", rarity = "Mythic", baseIncome = 9000, description = "The noob squad" },
	{ name = "Spongini Quackini", rarity = "Mythic", baseIncome = 9500, description = "Sponge duck combo" },
	{ name = "Cachorrito Melonito", rarity = "Mythic", baseIncome = 10000, description = "Puppy melon cuteness" },
	{ name = "Carloo", rarity = "Mythic", baseIncome = 10500, description = "Car goes vroom" },
	{ name = "Elefanto Frigo", rarity = "Mythic", baseIncome = 11000, description = "Fridge elephant chill" },
	{ name = "Carrotini Brainini", rarity = "Mythic", baseIncome = 11500, description = "Carrot brain genius" },
	{ name = "Centrucci Nuclucci", rarity = "Mythic", baseIncome = 12000, description = "Nuclear center power" },
	{ name = "Toiletto Focaccino", rarity = "Mythic", baseIncome = 12500, description = "Toilet bread fusion" },
	{ name = "Jacko Spaventosa", rarity = "Mythic", baseIncome = 13500, description = "Scary jack awakens" },
	{ name = "Bananito Bandito", rarity = "Mythic", baseIncome = 14500, description = "Banana bandit strikes" },
	{ name = "Tree Tree Tree Sahur", rarity = "Mythic", baseIncome = 15500, description = "Triple tree sahur" },
	{ name = "Fizzy Soda", rarity = "Mythic", baseIncome = 17200, description = "Carbonated chaos" },

	------------------------------------------------------------
	-- BRAINROT GOD (35 brainrots) | Income: $17,500-$295,000/s
	------------------------------------------------------------
	{ name = "Cocofanto Elefanto", rarity = "Brainrot God", baseIncome = 17500, description = "Coconut elephant deity" },
	{ name = "Antonio", rarity = "Brainrot God", baseIncome = 20000, description = "Just Antonio" },
	{ name = "Girafa Celestre", rarity = "Brainrot God", baseIncome = 23000, description = "Celestial giraffe ascends" },
	{ name = "Gattatino Neonino", rarity = "Brainrot God", baseIncome = 26000, description = "Neon cat glows" },
	{ name = "Gattatino Nyanino", rarity = "Brainrot God", baseIncome = 29000, description = "Nyan cat reborn" },
	{ name = "Chihuanini Taconini", rarity = "Brainrot God", baseIncome = 32000, description = "Taco chihuahua supreme" },
	{ name = "Matteo", rarity = "Brainrot God", baseIncome = 36000, description = "The one and only Matteo" },
	{ name = "Tralalero Tralala", rarity = "Brainrot God", baseIncome = 40000, description = "The OG tralalero" },
	{ name = "Los Crocodillitos", rarity = "Brainrot God", baseIncome = 45000, description = "Croc squad rolls in" },
	{ name = "Tigroligre Frutonni", rarity = "Brainrot God", baseIncome = 50000, description = "Fruity tiger liger" },
	{ name = "Odin Din Din Dun", rarity = "Brainrot God", baseIncome = 55000, description = "Nordic brainrot energy" },
	{ name = "Brainrot God Lucky Block", rarity = "Brainrot God", baseIncome = 60000, description = "Divine lucky block" },
	{ name = "Money Money Man", rarity = "Brainrot God", baseIncome = 65000, description = "Cash money walking" },
	{ name = "Alessio", rarity = "Brainrot God", baseIncome = 70000, description = "Alessio has arrived" },
	{ name = "Tralalita Tralala", rarity = "Brainrot God", baseIncome = 75000, description = "Female tralalero power" },
	{ name = "Statutino Libertino", rarity = "Brainrot God", baseIncome = 80000, description = "Liberty statue brainrot" },
	{ name = "Tipi Topi Taco", rarity = "Brainrot God", baseIncome = 85000, description = "Top tier taco" },
	{ name = "Unclito Samito", rarity = "Brainrot God", baseIncome = 90000, description = "Uncle Sam brainrot" },
	{ name = "Tukanno Bananno", rarity = "Brainrot God", baseIncome = 95000, description = "Toucan banana boss" },
	{ name = "Extinct Ballerina", rarity = "Brainrot God", baseIncome = 100000, description = "Fossil ballerina dances" },
	{ name = "Vampira Cappucina", rarity = "Brainrot God", baseIncome = 110000, description = "Vampire coffee sips" },
	{ name = "Espresso Signora", rarity = "Brainrot God", baseIncome = 120000, description = "Espresso lady supreme" },
	{ name = "Orcalero Orcala", rarity = "Brainrot God", baseIncome = 130000, description = "Orca tralalero fusion" },
	{ name = "Jacko Jack Jack", rarity = "Brainrot God", baseIncome = 140000, description = "Triple jack terror" },
	{ name = "Urubini Flamenguini", rarity = "Brainrot God", baseIncome = 150000, description = "Vulture flamingo dance" },
	{ name = "Trippi Troppi Troppa Trippa", rarity = "Brainrot God", baseIncome = 160000, description = "Maximum trip achieved" },
	{ name = "Capi Taco", rarity = "Brainrot God", baseIncome = 170000, description = "Captain taco leads" },
	{ name = "Los Chihuaninis", rarity = "Brainrot God", baseIncome = 180000, description = "Chihuahua army marches" },
	{ name = "Gattito Tacoto", rarity = "Brainrot God", baseIncome = 190000, description = "Taco cat supreme" },
	{ name = "Las Capuchinas", rarity = "Brainrot God", baseIncome = 200000, description = "The cappuccino sisters" },
	{ name = "Bulbito Bandito Traktorito", rarity = "Brainrot God", baseIncome = 220000, description = "Bulb bandit tractor" },
	{ name = "Ballerino Lololo", rarity = "Brainrot God", baseIncome = 240000, description = "Dancing lololo moves" },
	{ name = "Los Tungtungtungcitos", rarity = "Brainrot God", baseIncome = 260000, description = "Tung tung squad" },
	{ name = "Pop Pop Sahur", rarity = "Brainrot God", baseIncome = 280000, description = "Popping sahur beats" },
	{ name = "Piccione Macchina", rarity = "Brainrot God", baseIncome = 295000, description = "Machine pigeon ascends" },

	------------------------------------------------------------
	-- SECRET (108 brainrots) | Income: $300,000-$350,000,000/s
	------------------------------------------------------------
	{ name = "La Vacca Saturno Saturnita", rarity = "Secret", baseIncome = 300000, description = "Saturn cow from space" },
	{ name = "La Cucaracha", rarity = "Secret", baseIncome = 400000, description = "The cockroach anthem" },
	{ name = "Los Combinasionas", rarity = "Secret", baseIncome = 500000, description = "The ultimate combo" },
	{ name = "Los Tralaleritos", rarity = "Secret", baseIncome = 600000, description = "Tiny tralalero squad" },
	{ name = "Los Tortus", rarity = "Secret", baseIncome = 700000, description = "Tortoise gang" },
	{ name = "Zombie Tralala", rarity = "Secret", baseIncome = 800000, description = "Undead tralalero walks" },
	{ name = "Extinct Tralalero", rarity = "Secret", baseIncome = 900000, description = "Fossil tralalero found" },
	{ name = "Fragola La La La", rarity = "Secret", baseIncome = 1000000, description = "Strawberry sings" },
	{ name = "Los Spyderinis", rarity = "Secret", baseIncome = 1200000, description = "Spider squad crawls" },
	{ name = "Guerriro Digitale", rarity = "Secret", baseIncome = 1400000, description = "Digital warrior fights" },
	{ name = "Boatito Auratito", rarity = "Secret", baseIncome = 1600000, description = "Golden boat sails" },
	{ name = "Vulturino Skeletono", rarity = "Secret", baseIncome = 1800000, description = "Skeleton vulture soars" },
	{ name = "Bisonte Giuppitere", rarity = "Secret", baseIncome = 2000000, description = "Jupiter bison charges" },
	{ name = "Jackorilla", rarity = "Secret", baseIncome = 2300000, description = "Jack gorilla combo" },
	{ name = "Sammyni Spyderini", rarity = "Secret", baseIncome = 2600000, description = "Sammy the spider" },
	{ name = "Torrtuginni Dragonfrutini", rarity = "Secret", baseIncome = 3000000, description = "Dragon fruit tortoise" },
	{ name = "Dul Dul Dul", rarity = "Secret", baseIncome = 3500000, description = "Dul dul dul beats" },
	{ name = "Blackhole Goat", rarity = "Secret", baseIncome = 4000000, description = "Cosmic goat consumes" },
	{ name = "Chachechi", rarity = "Secret", baseIncome = 4500000, description = "Cha che chi mystery" },
	{ name = "Agarrini la Palini", rarity = "Secret", baseIncome = 5000000, description = "Grab the shovel" },
	{ name = "Karkerkar Kurkur", rarity = "Secret", baseIncome = 5500000, description = "Karker kurkur madness" },
	{ name = "Los Matteos", rarity = "Secret", baseIncome = 6000000, description = "The Matteo squad" },
	{ name = "Trenostruzzo Turbo 4000", rarity = "Secret", baseIncome = 7000000, description = "Turbo train ostrich" },
	{ name = "Los Spooky Combinasionas", rarity = "Secret", baseIncome = 8000000, description = "Spooky combo squad" },
	{ name = "La Grande Combinasion", rarity = "Secret", baseIncome = 9000000, description = "The grand combination" },
	{ name = "Chicleteira Noelteira", rarity = "Secret", baseIncome = 10000000, description = "Christmas gum tree" },
	{ name = "Chimnino", rarity = "Secret", baseIncome = 11000000, description = "Little chimney energy" },
	{ name = "Chicleteirina Bicicleteirina", rarity = "Secret", baseIncome = 12000000, description = "Gum bicycle rides" },
	{ name = "Los Mobilis", rarity = "Secret", baseIncome = 13000000, description = "The mobile squad" },
	{ name = "67", rarity = "Secret", baseIncome = 14000000, description = "Just the number 67" },
	{ name = "Rang Ring Bus", rarity = "Secret", baseIncome = 15000000, description = "Ring ring bus coming" },
	{ name = "Noo my Present", rarity = "Secret", baseIncome = 16000000, description = "Nooo not my present" },
	{ name = "Los Nooo My Hotspotsitos", rarity = "Secret", baseIncome = 17000000, description = "Hotspot squad panics" },
	{ name = "Arcadopus", rarity = "Secret", baseIncome = 18000000, description = "Arcade octopus plays" },
	{ name = "Noo my Candy", rarity = "Secret", baseIncome = 19000000, description = "Candy crisis unfolds" },
	{ name = "Pot Hotspot", rarity = "Secret", baseIncome = 20000000, description = "Pot of hotspot wifi" },
	{ name = "Los Quesadillas", rarity = "Secret", baseIncome = 21000000, description = "Quesadilla squad" },
	{ name = "Burrito Bandito", rarity = "Secret", baseIncome = 22000000, description = "Burrito outlaw rolls" },
	{ name = "Chill Puppy", rarity = "Secret", baseIncome = 23000000, description = "Chillin puppy vibes" },
	{ name = "Quesadillo Vampiro", rarity = "Secret", baseIncome = 24000000, description = "Vampire quesadilla bites" },
	{ name = "Ho Ho Ho Sahur", rarity = "Secret", baseIncome = 25000000, description = "Holiday sahur laughs" },
	{ name = "Job Job Job Sahur", rarity = "Secret", baseIncome = 26000000, description = "Working sahur hustle" },
	{ name = "Frankentteo", rarity = "Secret", baseIncome = 27000000, description = "Frankenstein Matteo lives" },
	{ name = "Los Trios", rarity = "Secret", baseIncome = 28000000, description = "The trio squad" },
	{ name = "Karker Sahur", rarity = "Secret", baseIncome = 29000000, description = "Karker sahur beats" },
	{ name = "Las Vaquitas Saturnitas", rarity = "Secret", baseIncome = 30000000, description = "Saturn cow sisters" },
	{ name = "Los Karkeritos", rarity = "Secret", baseIncome = 32000000, description = "Little karker squad" },
	{ name = "Extinct Matteo", rarity = "Secret", baseIncome = 34000000, description = "Fossil Matteo found" },
	{ name = "Pumpkini Spyderini", rarity = "Secret", baseIncome = 36000000, description = "Pumpkin spider spooks" },
	{ name = "Rocco Disco", rarity = "Secret", baseIncome = 38000000, description = "Disco rock party" },
	{ name = "Reindeer Tralala", rarity = "Secret", baseIncome = 40000000, description = "Holiday tralalero rides" },
	{ name = "La Karkerkar Combinasion", rarity = "Secret", baseIncome = 42000000, description = "Karker combo supreme" },
	{ name = "Yess my Examine", rarity = "Secret", baseIncome = 44000000, description = "Yes my examine works" },
	{ name = "Mieteteira Bicicleteira", rarity = "Secret", baseIncome = 46000000, description = "Harvest bicycle rides" },
	{ name = "Chicleteira Bicicleteira", rarity = "Secret", baseIncome = 48000000, description = "Gum bicycle deluxe" },
	{ name = "Los 67", rarity = "Secret", baseIncome = 50000000, description = "The 67 squad" },
	{ name = "Secret Lucky Block", rarity = "Secret", baseIncome = 52000000, description = "Secret block surprise" },
	{ name = "Noo my Heart", rarity = "Secret", baseIncome = 54000000, description = "Heart crisis moment" },
	{ name = "Swaggy Bros", rarity = "Secret", baseIncome = 56000000, description = "Bros with swag" },
	{ name = "Bacuru and Egguru", rarity = "Secret", baseIncome = 58000000, description = "Bacu and egg duo" },
	{ name = "Esok Sekolah", rarity = "Secret", baseIncome = 60000000, description = "Tomorrow is school" },
	{ name = "Spinny Hammy", rarity = "Secret", baseIncome = 65000000, description = "Spinning hamster rolls" },
	{ name = "Tuff Toucan", rarity = "Secret", baseIncome = 70000000, description = "Tough toucan stands" },
	{ name = "Chicleteira Cupideira", rarity = "Secret", baseIncome = 75000000, description = "Cupid gum shoots" },
	{ name = "Los 25", rarity = "Secret", baseIncome = 80000000, description = "The 25 squad" },
	{ name = "La Spooky Grande", rarity = "Secret", baseIncome = 85000000, description = "Big spooky combo" },
	{ name = "Money Money Reindeer", rarity = "Secret", baseIncome = 90000000, description = "Cash reindeer delivers" },
	{ name = "Brunito Marsito", rarity = "Secret", baseIncome = 95000000, description = "Bruno from Mars" },
	{ name = "Los Puggies", rarity = "Secret", baseIncome = 100000000, description = "Pug squad assembles" },
	{ name = "Eviledon", rarity = "Secret", baseIncome = 105000000, description = "Evil edon rises" },
	{ name = "Las Sis", rarity = "Secret", baseIncome = 110000000, description = "The sisters unite" },
	{ name = "Gobblino Uniciclino", rarity = "Secret", baseIncome = 115000000, description = "Goblin unicycle rides" },
	{ name = "La Extinct Grande", rarity = "Secret", baseIncome = 120000000, description = "Grand extinction event" },
	{ name = "W or L", rarity = "Secret", baseIncome = 125000000, description = "Win or lose moment" },
	{ name = "Money Money Puggy", rarity = "Secret", baseIncome = 130000000, description = "Cash pug waddles" },
	{ name = "La Romantic Grande", rarity = "Secret", baseIncome = 135000000, description = "Grand romantic combo" },
	{ name = "Los Candies", rarity = "Secret", baseIncome = 140000000, description = "Candy squad sweet" },
	{ name = "La Jolly Grande", rarity = "Secret", baseIncome = 145000000, description = "Grand jolly combo" },
	{ name = "List List List Sahur", rarity = "Secret", baseIncome = 150000000, description = "Sahur list drops" },
	{ name = "Spaghetti Tualetti", rarity = "Secret", baseIncome = 160000000, description = "Spaghetti toilet combo" },
	{ name = "Orcaledon", rarity = "Secret", baseIncome = 170000000, description = "Orca edon fusion" },
	{ name = "Nuclearo Dinossauro", rarity = "Secret", baseIncome = 180000000, description = "Nuclear dinosaur stomps" },
	{ name = "Los Spaghettis", rarity = "Secret", baseIncome = 190000000, description = "Spaghetti squad" },
	{ name = "Chipso and Queso", rarity = "Secret", baseIncome = 200000000, description = "Chips and cheese duo" },
	{ name = "Los Jolly Combinasionas", rarity = "Secret", baseIncome = 210000000, description = "Jolly combo squad" },
	{ name = "Tang Tang Keletang", rarity = "Secret", baseIncome = 220000000, description = "Tang tang beats" },
	{ name = "Ketupat Kepat", rarity = "Secret", baseIncome = 230000000, description = "Ketupat woven tight" },
	{ name = "La Taco Combinasion", rarity = "Secret", baseIncome = 240000000, description = "Taco combo supreme" },
	{ name = "Los Bros", rarity = "Secret", baseIncome = 250000000, description = "The bros squad" },
	{ name = "Tictac Sahur", rarity = "Secret", baseIncome = 260000000, description = "Tictac sahur ticks" },
	{ name = "Chillin Chili", rarity = "Secret", baseIncome = 265000000, description = "Chili peppers chill" },
	{ name = "La Ginger Sekolah", rarity = "Secret", baseIncome = 270000000, description = "Ginger school combo" },
	{ name = "La Secret Combinasion", rarity = "Secret", baseIncome = 280000000, description = "The secret combination" },
	{ name = "Jolly Jolly Sahur", rarity = "Secret", baseIncome = 290000000, description = "Double jolly sahur" },
	{ name = "Rosetti Tualetti", rarity = "Secret", baseIncome = 295000000, description = "Rose toilet elegance" },
	{ name = "Popcuru and Fizzuru", rarity = "Secret", baseIncome = 300000000, description = "Popcorn fizzy duo" },
	{ name = "La Casa Boo", rarity = "Secret", baseIncome = 305000000, description = "Spooky house haunts" },
	{ name = "Garama and Madundung", rarity = "Secret", baseIncome = 310000000, description = "Garam madundung duo" },
	{ name = "Los Primos", rarity = "Secret", baseIncome = 315000000, description = "The cousins squad" },
	{ name = "Fragrama and Chocrama", rarity = "Secret", baseIncome = 320000000, description = "Strawberry chocolate duo" },
	{ name = "Spooky and Pumpky", rarity = "Secret", baseIncome = 322000000, description = "Spooky pumpkin duo" },
	{ name = "Burguro And Fryuro", rarity = "Secret", baseIncome = 325000000, description = "Burger fry combo" },
	{ name = "Reinito Sleighito", rarity = "Secret", baseIncome = 328000000, description = "Reindeer sleigh rides" },
	{ name = "Cooki and Milki", rarity = "Secret", baseIncome = 330000000, description = "Cookie milk perfection" },
	{ name = "Capitano Moby", rarity = "Secret", baseIncome = 333000000, description = "Captain whale sails" },
	{ name = "La Supreme Combinasion", rarity = "Secret", baseIncome = 338000000, description = "Supreme ultimate combo" },
	{ name = "Ginger Gerat", rarity = "Secret", baseIncome = 340000000, description = "Ginger greatness" },
	{ name = "Ketupat Bros", rarity = "Secret", baseIncome = 342000000, description = "Ketupat brothers" },
	{ name = "Rosey and Teddy", rarity = "Secret", baseIncome = 345000000, description = "Rose teddy love" },
	{ name = "Cerberus", rarity = "Secret", baseIncome = 347000000, description = "Three-headed guardian" },
	{ name = "Hydra Dragon Cannelloni", rarity = "Secret", baseIncome = 348000000, description = "Multi-head dragon pasta" },
	{ name = "Dragon Cannelloni", rarity = "Secret", baseIncome = 349000000, description = "Dragon pasta breathes fire" },
	{ name = "Dragon Gingerini", rarity = "Secret", baseIncome = 350000000, description = "Ginger dragon supreme" },

	------------------------------------------------------------
	-- OG (3 brainrots) | Rarest in the game
	------------------------------------------------------------
	{ name = "Strawberry Elephant", rarity = "OG", baseIncome = 750000000, description = "The rarest elephant - best in game" },
	{ name = "Meowl", rarity = "OG", baseIncome = 550000000, description = "Cat owl hybrid legend" },
	{ name = "Skibidi Toilet", rarity = "OG", baseIncome = 400000000, description = "The OG toilet - buffed from Secret" },
}

function BrainrotCatalog.GetBrainrotsByRarity(rarity)
	local result = {}
	for _, brainrot in ipairs(BrainrotCatalog.Brainrots) do
		if brainrot.rarity == rarity then
			table.insert(result, brainrot)
		end
	end
	return result
end

function BrainrotCatalog.GetBrainrotByName(name)
	for _, brainrot in ipairs(BrainrotCatalog.Brainrots) do
		if brainrot.name == name then
			return brainrot
		end
	end
	return nil
end

return BrainrotCatalog
