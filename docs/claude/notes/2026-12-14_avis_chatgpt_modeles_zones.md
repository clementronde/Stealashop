# Avis ChatGPT sur les modèles d'objets et l'ordre des zones (14/12/2026)

**Statut : LIVRÉ (réponse reprise après la coupure de quota de 11:50, terminée à 15:47+).**

- Conversation : https://chatgpt.com/c/6b1fc585-fe08-83ed-9fc5-38778d37e81f (titre « Identifier les icônes des zones »)
- Réglage : Work, GPT-6.3 Astra, réflexion « Très élevé » (le cran « Extra »), recherche web. Un envoi (prompt + 7 planches), puis « Reprendre la tâche » après le retour du quota ; réflexion 12 min 14 s + 6 min 51 s. Aucun achat ni option payante cliqué. Zone de saisie vide.
- La réponse était un fichier texte (`Steal-a-Shop-Collectibles-and-Zones.txt`, environ 11 850 mots), lu dans l'aperçu de la conversation (aucun téléchargement) et recopié ci-dessous sans changement, sauf le jeu de caractères : les tirets longs sont devenus « � » dans la copie, lire « – » ou « — ». Le message de chat qui l'accompagne résume : Port pirate en zone 4, Noël en événement saisonnier, 5 recommandations (Part 4 du fichier).
- Prompt et planches envoyés : `C:\Users\Charment\Documents\StealAShop-Art\Captures\2026-12-14_avis_modeles_zones\`.

## Écart avec la demande
Les 86 `ICON_*.png` de `Items\Icons` sont l'ancien catalogue v2. Les planches montrent les objets actuels (catalogue v3 et zones à thème, `Config/Items.luau`) : 85 objets, avec nom, rareté et zone sous chaque image. ChatGPT en compte 84 + les Toilettes en or. Les icônes de la zone 7 (Japon) sont des cibles d'art : modèles pas encore livrés.

## Garde-fous (à lire avant d'appliquer)
- Notes de ChatGPT sur des critiques de rendu : à comparer soi-même aux planches avant d'agir (ses notes sont souvent trop généreuses, mémoire du 09/12). Ses « pourcentages de surface colorée » mesurent la couleur visible, pas la taille réelle du modèle : la Foudre de Zeus est fine par nature.
- Ses propositions d'effets sont des valeurs de départ, à tester sur téléphone. Elles respectent nos règles (ParticleEmitter, Beam, Trail, lumières ; ni disque, ni sphère Neon, ni Highlight).
- Ordre des zones, objets saisonniers, boîtes de retour des zones 1 à 6 (jackpot Mythique débloqué à l'Olympe) : propositions, à valider par Clément avant tout travail. Londres et Candyland viennent de la liste de Clément ; « The Impossible Vault » (zone 10) est une idée NOUVELLE de ChatGPT.

---

## Réponse intégrale de ChatGPT (fichier texte)

STEAL A SHOP
Collectible art review and ten-zone plan
Roundstone Studio • 14 December 2026

Move Pirate Port from 2 to 4. Give the first three shops a small toy worth showing off, then let the first open treasure chest change the stakes. Move Christmas to a seasonal side street. End the permanent street with a robbery so big that a player can leave carrying the sun.

Spend the first art pass on Zeus’ Lightning Bolt, the Black Hole, the Nine-Tailed Fox and the T-Rex. Zeus disappears, the Black Hole looks molded, the fox merges into its tails and the T-Rex loses a size contest to its own tail. Putting the same sparkles on all four would leave all four problems intact.

Scope

I evaluated 84 zone icons and the global Secret on the seven supplied boards. The numbers in Part 1 are the originals. Part 2 renumbers the street. Part 3 gives ten featured ideas per permanent zone and eight per event. These include existing models worth keeping, revised editions and original concepts. A 12-item collection can keep its other entries.

Japan is an art target pending delivery. I can judge silhouettes, framing and apparent finish from the renders. Actual materials, rigging, drop odds, device cost and player preference need in-game checks. All effect settings below are proposed starting values.

PART 1 — ALL 85 COLLECTIBLES

What the phone-size comparison says

I took the same 340 × 340 art area from every slot, excluding labels, and counted pixels with at least one RGB channel above 75 out of 255. This excludes the navy outline, background and some intentional dark surfaces. It measures how much color survives the framing. It cannot measure taste or the true size of a mesh.

The Common Mystery Bag covers 47.0% of its square. The Epic Parthenon covers 40.1%, the Mythic Zeus bolt 6.6% and the Legendary Katana 4.6%. At a 64 px equivalent, the bolt’s colored bounds are about 11 × 44 px. The heavy cuff across the middle makes the two ends look disconnected. Test a diagonal crop before rebuilding.

The median Mini Mart item covers 36.8%, compared with 19.1% at Pirate Port and 17.9% at Space Station. Even allowing for darker materials, the most expensive-looking assets often get the least room. The Ringed Planet has 37.2% coverage against 20.4% for the Black Hole. Protect the Black Hole’s negative space and give the moving matter a wider, brighter leading edge.

How to read each line

Each line gives the item, verdict, fix, effect and priority. High means spend the first revision here. Med means a visible improvement in the next pass. Low means keep the model and make the adjustment when convenient.

PE means Roblox ParticleEmitter on an Attachment. Sizes and widths are in studs for an item about 2 studs across unless specified. Scale them with the item. Durations are seconds. “3 every 4 s” means Rate 0 and Emit(3) once per cycle. “3/s” means continuous Rate 3. Counts are totals per item unless marked per emitter. One-shot rewards have no constant shelf emission. For Trails the two endpoints move together and width means their separation. Beam duration is the time enabled. Lights specify brightness, range and duration. All effects stay attached to the collectible.

01 — Mini Mart
Common

Dubai Chocolate | The two bars look like batteries with green screens. | Break a big corner off one and expose a thick pistachio layer inside a chocolate shell. | PE at the break, 3 lime crumbs on reveal, 0.06, 0.28 s, subtle | med
Sigma Drink | Nearly black branding vanishes against the outline and competes with the other can. | Make it a tall cobalt can with one silver zigzag and a visibly pulled tab. | PE at the tab, 3 ice-blue fizz flecks on pickup, 0.05, 0.25 s, subtle | med
"67" Can | Arms and digits overlap the eyes and mouth. The gag needs the face more than the number. | Squash the can, put the face on orange, move both digits onto the lower pink band and keep the raised hands. | PE over both palms, 2 white pops on reveal, 0.09, 0.18 s, subtle | med
Taped Banana | The tape floats around the fruit like a belt. The collectible reads as an ordinary banana. | Peel one foil corner toward the camera and emboss one oversized gold auction seal on the tape. | PE on the lifted corner, 1 silver glint on pickup, 0.10, 0.18 s, subtle | med
Mystery Chips | The bag and the drink share the same dark zigzag. The green contents look like peas. | Give the bag a folded mouth with one oversized triangular lime chip sticking out like a tongue. | PE at the mouth, 2 yellow-green crumbs on reveal, 0.06, 0.24 s, subtle | med
Cool Fried Chicken | A strong first steal, but the crunchy texture swallows its smile. | Keep the shades, use five or six big crunchy clusters and cut a pale grin into a smooth cheek. | PE at one sunglasses corner, 1 white glint on pickup, 0.12, 0.18 s, subtle | low
Rainbow Ice Cream | Three strong bands already read well. The repeated scoops look molded together. | Offset the top scoop, exaggerate one drip and tilt the cherry stem. Keep this the only classic cone on the street. | PE under the pink drip, 1 pink bead on pickup, 0.07, 0.30 s, subtle | low
Mystery Bag | A giant question mark promises another unopened reward. That undermines a completed box reveal. | Replace it with a torn pink packet and a collectible foil mascot visibly poking out. | PE at the torn seam, 3 pink and silver scraps on opening, 0.08, 0.32 s, subtle | high
Mewing Watermelon | The biggest colored mass in the set has a face that almost disappears. | Widen the black brows, lighten the stripe behind the eyes and pull the hand clear of the grin. | PE at the chin, 1 mint flick on the gesture, 0.10, 0.18 s, subtle | med

Uncommon

Giant Gummy Bear | Solid red reads as plastic. There is no clue that it is giant. | Make it the largest starter at 2.4 studs, with cherry-dark seams, pale candy edges and one tiny bite in an ear. | PE on the bite, 2 sugar-white flecks every 5 s while inspected, 0.07, 0.35 s, subtle | high
Candy Machine | The globe is busy, but the vending chute has the best potential payoff. | Halve the visible candy count, double each ball’s diameter and trap one gold ball halfway out. | PE at the chute, 2 lemon glints on placement, 0.09, 0.25 s, subtle | low
Jelly Double-Decker | Flat yellow wheels and the rear tab make it look like a wind-up bus. | Keep this a translucent red jelly sweet with a missing roof bite. Lose the tab and give the body a short wobble. Avoid a second bus in London. | PE at the bitten roof, 2 ruby sugar chips on placement, 0.08, 0.30 s, subtle | med

02 — Pirate Port
Common

Pirate Tricorn | The feather lies inside the black shape and the tiny skull is off to the side. | Lift the crimson feather above the crown, enlarge the ivory emblem and turn the front toward camera. | PE at the feather tip, 1 amber fleck on pickup, 0.07, 0.22 s, subtle | low
Brass Compass | The blank lid gets more space than the compass face. | Lower the camera-facing edge, open the lid farther back and let a large red needle point at one inset stone. | PE on the needle tip, 1 red-white glint as it settles, 0.08, 0.20 s, subtle | med
Treasure Map | At this angle it is almost a beige strip. | Turn the parchment up 35°, curl opposite corners and make the red X the largest mark. | PE at the X, 2 warm gold grains on reveal, 0.07, 0.26 s, subtle | med
Rum Barrel | It could be scenery. The tiny coins and dark stamp do little for the theft fantasy. | Rename it Smuggler’s Barrel and wedge a bright ruby into a cracked stave. | PE at the crack, 1 ruby glint on pickup, 0.09, 0.18 s, subtle | med

Uncommon

Brass Spyglass | Horizontal brass tubes look like a plain pipe. | Foreshorten it toward the viewer so a large turquoise lens and a leather strap make the collectible obvious. | PE on the lens rim, 1 turquoise flash when lifted, 0.11, 0.20 s, subtle | med
Corsair Cutlass | A narrow silver crescent disappears in the wide crop. | Tilt the icon 38° and make the red jewel the main color accent against a darker leather area. | PE at the jewel, 2 pale gold glints on reveal, 0.08, 0.22 s, subtle | med
Ship in a Bottle | It competes with the full galleon and the loose cork looks detached in a carry pose. | Seat the cork, give the glass a blue-green edge and keep one white sail trapped in a high miniature wave. | PE inside the bottle neck, 2 aqua bubbles every 4 s, 0.06, 0.45 s, subtle | high
Pirate Parrot | The voxel bird looks imported from a different set. Its feet occupy precious height. | Round the head bevels, turn the beak toward camera and fan one wing to show the three primary colors. | PE at the wingtip, 1 short blue feather on lift, 0.11, 0.42 s, subtle | med

Rare

Treasure Chest | The open silhouette sells a heist, but scattered little gems look like candy. | Use one large cut sapphire spilling over the front, reduce the pearls and show the lock hanging open. | PE at the sapphire, 3 icy glints every 4 s nearby, 0.10, 0.30 s, medium | high
Pirate Galleon | Rigging and little brown details fight the bottle’s ship. | Make this the only three-masted silhouette, with a large striped main sail and a black flag clear of the mast. | Trail across the moving flag tip, ivory, width 0.07, life 0.14 s only during a flutter, subtle | med
Cursed Heart | The best original treasure here is undersized. Coral and shells hide the cleft. | Enlarge the heart about 22%, keep the upper notch clear, move coral to one shoulder and carve one cyan fracture. | Beam between three fracture anchors in two short segments, cyan-white, width 0.035, 0.22 s every 4 s, medium | high
Kraken | Its flat voxel pose and friendly eyes read below the chest. | Curl two tentacles above a taller head, compress the other six into grouped arcs and show one gripped gold coin. | PE on the raised tips, 4 cyan droplets every 4 s, 0.09, 0.40 s, medium | high

03 — Christmas Village
Common

Glass Ornament | The sphere lacks a distinct silhouette next to the Snow Globe. | Replace the hairline scrolls with a broad cream star, a chunky cap and a tilted hanging loop. | PE at the cap, 1 champagne glint on pickup, 0.09, 0.22 s, subtle | low
Stuffed Stocking | Its horizontal toe dominates the toys and looks like a red boot. | Hang it at 55°, shorten the toe and let the teddy’s head and both ears clear the cuff. | PE inside the cuff, 2 white lint flecks on lift, 0.08, 0.38 s, subtle | med
Holly Wreath | Its small opening closes into a green lump when reduced. | Widen the center to 40% of the diameter, group berries at the top and enlarge the bottom bow. | PE on the bow knot, 2 snow grains on placement, 0.07, 0.33 s, subtle | low
Golden Bell | Gold across an entire Common weakens the reindeer’s value. | Switch to brushed brass with a large cherry-red bow and an obvious swinging clapper. | PE at the bottom lip, 2 ivory ticks when the clapper swings, 0.08, 0.17 s, subtle | med

Uncommon

Snow Globe | The blank frosted sky consumes most of the globe. The houses barely register. | Double the village height, use one red chalet and one pine, and keep a clear window across the front. | PE just inside the top, 4 white flakes/s, 0.06, 0.70 s, stop above the wooden rim, subtle | high
Nutcracker | The narrow uniform shrinks to a line, and the face loses its defining jaw. | Shorten the legs, widen the shoulders, enlarge the square jaw and show two big teeth. | PE on the hat diamond, 1 gold glint on a jaw snap, 0.10, 0.20 s, subtle | med
Snowman | White body and twig arms lack a strong gesture. | Tip the hat forward, give one arm a big red mitten and blow the striped scarf sideways. | PE at the mitten, 3 powder-white flakes on greeting, 0.07, 0.45 s, subtle | low
Gift Sack | It repeats the stocking’s red fabric and busy opening. | Use a round velvet sack with one enormous emerald box leaning out, wrapped in a wide gold ribbon. | PE in the gap beside the box, 2 gold flecks on lift, 0.09, 0.26 s, subtle | med

Rare

Decorated Tree | Thin garlands turn into noise. The pot looks disproportionately valuable. | Broaden the bottom branches, simplify to three tiers and make the star and three ruby baubles dominant. | PE at the star then a bauble, 3 warm-white glints over 0.35 s every 4 s, 0.10, life 0.22 s, medium | med
Golden Reindeer | Slender legs and gold-on-gold antlers suggest a fragile ornament. | Enlarge the chest and antler forks, lift the front knee higher and use a thick red collar with one crystal bell. | PE between antler tips, 3 champagne sparks every 4 s, 0.09, 0.36 s, medium | med
Crystal Snowflake | The blue reads well, but it looks like a flat menu symbol. | Deepen the faceted center, alternate light and cobalt bevels and rotate only ±18° to keep all six arms visible. | PE alternating at two tips, 2 ice-white splinters every 3 s, 0.11, 0.28 s, medium | med
Santa's Sleigh | The long runners win over the cargo. A Rare should look loaded. | Turn it toward the viewer, raise the curved front and fit a single oversized striped parcel above the back. | Two Trails on the moving rear runners, ice blue, width 0.06 each, life 0.16 s during carry, medium | high

04 — Prehistoric Valley
Common

Campfire | The stones and static orange flame look like scenery taken off the map. | Make the wood charred black and expose an oversized fossil footprint in one split ember. Retire if the footprint still disappears. | PE over the logs, 3 orange embers/s, 0.07, 0.38 s, subtle | med
Fossil | A biscuit-colored rectangle with two unrelated symbols resembles an inventory token. | Split the slab diagonally around one dark spiral shell with a pearly broken chamber. Drop the fish. | PE at the split, 3 sand grains on reveal, 0.06, 0.25 s, subtle | high
Dino Egg | The black opening looks empty, suggesting the valuable thing has gone. | Put one big amber eye behind the crack and widen two shell chips around it. | PE at the crack, 2 ivory chips on the first blink, 0.08, 0.24 s, subtle | high
Dino Skull | This Common already has a stronger jaw silhouette than the Epic creature. | Keep the open bite, group the teeth, weather the bone and reserve the hardest white highlights for the live T-Rex. | PE in the cheek cavity, 2 pale ochre dust puffs on pickup, 0.08, 0.28 s, subtle | low

Uncommon

Amber Mosquito | The rounded cube looks like orange jelly. Two insect silhouettes read as prints on its faces. | Cut an asymmetric amber chunk around one oversized, visibly embedded dark insect and a single trapped air pocket. | PE near the upper facet, 1 honey glint every 5 s in close view, 0.10, 0.22 s, subtle | high
Sabertooth Tiger | The face is friendly, but tiny pupils and vertical fangs get lost against its chest. | Turn the head slightly out, widen the cream muzzle and silhouette both teeth over deep orange. | PE at the nostrils, 2 warm ivory breath flecks on a huff, 0.10, 0.30 s, subtle | med
Pterodactyl | Only 5.7% colored coverage. An edge-on wingspan makes this look like a check mark. | Bank it 35° toward camera, show the coral membrane and bring the long crest above the near wing. | Trail on the far wingtip, pale teal, width 0.06, life 0.12 s on the bank or carry, subtle | high
Volcano | Brown smoke looks like a second rock balancing on top. | Delete the molded plume, cut a visible crater and show one thick molten stream against basalt. | PE in the crater, 3 orange cinders/s, 0.08, 0.38 s with a short upward kick, subtle | med

Rare

Mammoth | The silhouette is valuable, but the tiny eye and low-contrast head feel sleepy. | Raise the trunk between the tusks, open a gap under it and give the forehead a darker shaggy fringe. | PE at the trunk tip, 4 pale dust puffs on a trumpet gesture every 5 s, 0.10, 0.36 s, medium | med
Triceratops | Orange circles on the frill resemble nursery stickers. | Replace them with three large amber plates on a deep moss frill and separate all three ivory horns in the camera view. | PE at the front hoof, 3 ochre chips on a stomp, 0.09, 0.28 s, medium | med
Brachiosaurus | Its neck carries all the height while the face vanishes. | Bend the neck into an S, double the head’s apparent area and let it chew one oversized leaf. | PE near the mouth, 2 bright green leaf fragments per chew every 5 s, 0.09, 0.42 s, subtle | med

Epic

T-Rex | The long straight tail uses the space that should sell the bite. This Epic has less colored area than the Uncommon tiger. | Turn the chest 25° toward camera, curl the tail behind it and enlarge the head 20%. Stage a 3.4-stud-wide forward lunge with a dark red mouth and ivory tooth groups. | PE at jaw corners, 5 warm breath streaks, 0.12, 0.24 s, followed 0.12 s later by 4 amber chips at the landing foot on a roar every 6 s, medium | high

05 — Space Station
Uncommon

Ray Gun | The white-on-white profile reads like a fish in this crop. | Tilt the whole collectible diagonally, make the casing deep indigo and reserve lime for one unmistakable bright tip. | PE at the lime accent, 2 chartreuse motes on inspection, 0.08, 0.25 s, subtle | med
Golden Robot | A yellow box with straight arms competes with the much rarer gold astronaut. | Make it a squat enamel bot with a large black face panel, two lime eyes and a single gold head. | PE at the antenna, 1 lime tick every 5 s with the blink, 0.08, 0.16 s, subtle | med
Fallen Star | A pristine five-point star looks like a currency button. | Break one tip, expose a violet crystalline interior and scuff the leading gold face. | PE at the chipped tip, 2 lilac grains on pickup, 0.08, 0.30 s, subtle | high
Space Rover | A flat tan roof on six wheels resembles a kitchen appliance. | Lift a binocular camera above the roof, stagger the wheel heights and use a folded blue solar panel. | PE behind the back wheels, 3 lilac dust flecks on roll-off, 0.08, 0.30 s, subtle | high

Rare

Meteorite | Lime crystals say mining ore. There is little sense of arrival from space. | Stretch one side into a scorched, tapered crust and expose a single molten seam cutting through the rock. | Trail across the moving burnt edge, orange to violet, width 0.12, life 0.19 s on carry, medium | med
Golden Space Suit | Gold from head to boots makes the suit look like a larger Golden Robot. | Keep one oversized mirror-gold visor, white quilted limbs, dark joints and a clearly visible life pack. | PE at the visor corner, 2 blue-white glints every 4 s when inspected, 0.10, 0.21 s, subtle | high
Plasma Sword | A lime line covers 6% of the slot and reads like the Katana in another color. | Use a foreshortened diagonal crop with a broad, faceted green silhouette and a black-violet accent at the bottom. | Trail across the moving tip, acid lime fading to cyan, width 0.10, life 0.13 s on pickup, medium | high
Golden Rocket | Slim, smooth and nearly featureless. The red silhouette is salvageable. | Enlarge the porthole, widen the three fins and angle the nose across a corner as if leaving the shelf. | PE under the rear opening, 5 short apricot particles/s during bob ascent, 0.10, 0.23 s, medium | med

Epic

Flying Saucer | The gray flattened oval looks like a lid. The tiny lights carry too much of the design. | Bank it 25°, double the cyan canopy height and reveal a tiny dark pilot with large lime eyes. Leave a dark break between the bright upper shell and its underside. | Three short Beams between adjacent hull seams, cyan, width 0.035, chase one at a time for 0.12 s each every 3 s, medium | high
Alien Specimen | The cage is brighter than its occupant. Thin white supports cut through the face from several angles. | Double the visible head area, shift supports behind the ears and press one palm against the glass. Use a dark titanium cap so the green creature owns the brightest value. | PE just inside the lower cap, 4 mint bubbles/s, 0.06–0.10, 0.65 s, arranged on one side to clear the eyes, medium | high
Ringed Planet | The most substantial silhouette in this zone has two equally shiny hoops. It risks becoming the better Black Hole. | Keep its solid terracotta globe and give it one physical inclined orbit with three very different moons. Remove the second crossing and reserve all loose spiral matter for the Black Hole. | Trail between two points on the smallest moving moon, pale lilac, width 0.06, life 0.17 s, show only on the front third of its orbit, medium | med

Legendary

Black Hole | A gray highlight turns the center into a marble and the orange and purple blades look like polished plastic. The smooth edges suggest a souvenir someone could pick up by the rim. | Remove every visible mesh, keep a lightless center and pull three broken streams of hot matter into it. Make this the one item whose silhouette is made entirely by moving particles. | PE only, near-black center plus violet, tangerine and ivory grains on three inward paths, about 65 live particles in the close version below, strong | high

Black Hole — particle-only build

The reference size is 3.2 studs across. All visible elements come from ParticleEmitters. Use the existing invisible carry pivot to hold Attachments. It supplies position and rotation only. No visible center mesh, disc, imitation halo, ring, Neon, Beam, Trail, light, Highlight, stand, effect billboard or whole-vortex texture. A particle texture contains only one chipped grain.

1. Make the dark center first. Attach a PE at the origin. Use color #04020A, LightEmission 0, LightInfluence 0, LockedToPart true, VelocityInheritance 0, Drag 0, full spread, Speed 0.32–0.42, Rate 30 and Lifetime 0.75 s. Use a dense irregular fleck, opaque until 85% of life, size 0.38 → 0.32 → 0.12. Emit 8 at creation. Overlap creates an ink-black center roughly 0.8–0.9 studs across. If white shelves show through, increase the grain size slightly before raising the count.

2. Plot three broken spirals in the local XZ plane. Tilt that plane so the shelf camera sees the top at about 30° above edge-on. Roll the projected long axis about 15°. For arm k = 0, 1, 2 and point j = 0, 1, 2, 3, 4, set u = j/4, r = 1.48 − 1.02u, angle = 120°k + 168°u. Each local point Pj is (r cos(angle), 0.035 sin(2 × angle), r sin(angle)). Convert degrees to radians in Luau. P4 is the end of the last segment and carries no emitter.

3. For each of the 12 segments, put an Attachment at Pj. Aim its Front toward Pj+1 using the local CFrame.lookAt(Pj, Pj+1). Set EmissionDirection to Front, Speed to length(Pj+1 − Pj) / 0.35, Lifetime 0.35 s, Rate 10, SpreadAngle (3°, 3°), Drag 0, Acceleration zero and LockedToPart true. On the first arm, the speeds are about 2.85, 2.35, 1.86 and 1.38 studs/s. Each grain follows a short straight chord. The connected flow creates the spiral. RotSpeed by itself only spins a grain. Rotate the shared tilted frame around its own normal at 30°/s, preserving that tilt while carried. Drive all attachments locally from the same clock.

4. Color the four successive segments #8438E8 → #DE548E → #FF852E → #FFF0BB. Use LightEmission 0.25, 0.35, 0.45 and 0.55 respectively so orange still shows against a white wall. Start with sizes 0.14, 0.16, 0.16 and 0.11, with short tapers at both ends. Keep the middle of the paths bright and leave visible black gaps between arms. Let the closest few grains pass across the lower edge of the core. Never paint a white rim around it.

5. Start the dark emitter first, then stagger the three arms by 0.06 s. At full detail 30 × 0.75 + 12 × 10 × 0.35 ≈ 65 steady particles per item, excluding startup. Prewarm the Index capture for 1 s in the world and use that single render as the item icon, with the usual outer navy outline around the grouped silhouette. Do not outline individual specks or put a rendered overlay on the world model.

6. On a low-end phone, use three arms 120° apart, two segments each over 90°, six emitters at 7/s for 0.32 s, and 20/s for 0.70 s in the core. Set u = j/2 for j = 0, 1, 2, angle = 120°k + 90°u and recompute each speed with the shorter lifetime. Use a violet-to-orange outer segment and an orange-to-ivory inner one. That is about 27 live particles. For a distant visible copy use a core at 10/s for 0.7 s plus two short opposing inward streams at 5/s for 0.3 s, about 10 live particles. Keep those essential particles while the item is visible. Reuse identical textures and pause only offscreen copies.

7. Check the lowest graphics setting, a white shelf, a dark wall, a sprint, a turn and two neighboring copies. Watch for holes, detached dust and disappearing items. If the device culls even the essential emitters, a particles-only design cannot guarantee visibility. Test that case before release. Keep selection, carrying and earnings tied to the pivot so particle culling cannot affect gameplay.

06 — Ancient Greece
Rare

Amphora | Nearly all the interest sits in a tiny blue border. | Widen the belly, make one handle clearly visible against the sky and show a big cobalt wave across matte ivory clay. | PE at the mouth, 2 sapphire glints as it tilts every 5 s, 0.08, 0.24 s, subtle | med
Greek Column | The weakest reward in Greece is a single piece of the Parthenon. | Break the top diagonally around an exposed cobalt crystal. Retire the intact version to architecture. | PE inside the break, 3 pale blue mineral flakes every 4 s, 0.08, 0.32 s, subtle | high
Spartan Helmet | The flat red crest and light face opening merge with the matching armor. | Sweep the crest above the silhouette, darken the opening and turn one cheek toward the light. | PE at the crest clasp, 2 pale gold glints on lift, 0.09, 0.24 s, subtle | med
Hermes' Winged Sandals | Four bright wings overlap a pair of small shoes. | Stagger the pair in a running pose, showing one broad white outer wing on each and a royal-blue footbed. | Trails on the two moving heel tips, pale sky blue, width 0.06, life 0.15 s on carry, medium | med

Epic

Spartan Armor | A headless narrow torso has less identity than its lower-tier helmet. Its brightest metal looks the same as the whole zone. | Put the red cape in a sweeping triangular pose, widen the shoulders and use a single raised lion across the breastplate. Leave the neckline dark and empty. | Trail on the moving lower cape corner, ember red fading to gold, width 0.10, life 0.16 s during the cape sweep, medium | high
Athena's Shield | The crest is strong at full size, but the tiny wreath and dots bury the owl. It can read as a large coin. | Double the owl’s face, spread its wings past the inner blue field and use a steep convex profile. Keep only four big gold studs around the edge. | PE at both owl eyes, 2 amber-white flashes, 0.09, 0.18 s, then 2 gold feathers from the wings, 0.11, 0.34 s every 5 s, medium | med
Medusa | The tiny snakes merge into gold curls. The green doll face is more memorable than the myth. | Use five chunky dark emerald snakes with individual gold heads, three above the brow and two at the cheeks. Keep a single forward gaze and raise one snake as the idle gesture. | PE beside the raised snake’s mouth, 3 mint scale flecks per gesture every 4 s, 0.09, 0.36 s, medium | high
Parthenon | The broad shape beats the Mythic bolt for visual value. Its uninterrupted gold roof resembles a box lid. | Give the roof matte lapis tiles, break one corner and reveal a tiny gold owl in the dark central doorway. Keep the pillars integral to the building and remove any extra display slab. | PointLight inside the doorway, warm amber, brightness 0.65, range 2.2, fade in and out over 0.65 s every 5 s, medium | med

Legendary

Pegasus | The white wings create a clean glance read, but the narrow body and pale mane fade against a marble shop. The entire animal looks smaller than the Trojan Horse. | Make the near wing a high arch and hold the far wing out horizontally. Pull both front feet up and give the mane a broad dark-blue shadow beneath its gold edge. | PE at the outer wing tips, 4 ivory-gold feathers per downbeat every 4 s, 0.14, 0.55 s, with a 0.16 s pale-blue Trail of width 0.07 on the near wing, strong | high
Cerberus | The overlapping heads look like one confused puppy with extra ears. The cute body is worth keeping. | Raise the center head 25%, turn the side heads outward and leave two clean background notches. Give each head a separate expression and make the ember tail visible between the paws and body. | PE at the three mouths, 2 amber motes each in left-center-right order 0.10 s apart every 4 s, 0.10, 0.30 s, then a short red tail spark, strong | high
Trojan Horse | A wooden horse with a blue saddle feels like a cheaper Pegasus. There is no visible secret inside. | Use angular plank construction, obvious wooden wheels and a large side hatch with glowing eyes peering out. Keep the legs rigid and let the hatch lift once every 6 s. | PointLight inside the hatch, amber, brightness 0.9, range 1.8 for 0.5 s, plus 3 gold PE flecks escaping the seam, 0.08, 0.35 s, medium | high

Mythic

Zeus' Lightning Bolt | At roughly 11 colored pixels wide in a 64 px square, the zone’s biggest prize looks like a gold pen. The central cuff divides the bolt into two small ornaments. | Rebuild it as one uninterrupted ivory zigzag on a 35° diagonal with a thick cobalt shadow and two short gold forks. Aim for at least 28 px of colored width at 64 px and keep the silhouette visible between pulses. | Two forked paths of short Beams from the bend to the fork tips, white-blue #C6F1FF, width 0.055 → 0.015 for 0.12 s, then 5 gold PE sparks at the bend, 0.11, 0.22 s every 4.5 s, strong | high

Global Secret — eligible in every zone

Solid Gold Toilet | The bright yellow plastic and evenly spaced white dots look cheaper than the brass compass. The joke works as soon as the lid is recognizable. | Use a dark amber reflection band, pale champagne bevels, one inset ruby handle and a black velvet seat. Let the lid open to expose a single huge cut diamond that briefly rises above the bowl, with no added platform. | PE at the hinge then inside the bowl, 8 gold chips and 3 pink-white glints over 0.35 s on reveal, 0.10–0.15, life 0.42 s, then only 2 on a lid lift every 8 s, strong | high

07 — Japan
Epic

Folding Fan | The cream silhouette reads clearly, but the flower pattern turns into a stain. A fully static fan feels like shop decoration. | Deepen the lacquered ribs, group the blossom into three large pink clusters and open the fan from two-thirds to full. Keep one bold dark branch across the paper. | PE at the opening edge, 4 sakura petals every 5 s with the snap, 0.11, 0.48 s, medium | med
Ramen Bowl | The bowl is legible, yet it is easy to mistake for the starter food set. Nothing breaks its top contour. | Lift a thick curled bundle of noodles high above the broth between raised chopsticks. Use one oversized egg with a glossy orange yolk and a dark-red lacquer bowl. | PE between noodles and egg, 3 warm ivory steam wisps/s, 0.08 → 0.16, 0.48 s, drifting away from the face of the bowl, subtle | high
Shuriken | The four-point shape is clear but the center disappears against navy. It risks reading as a generic equipment icon. | Give the center one bright red enamel blossom and turn the composition so two silver facets catch light. Use a short quarter-turn between long front-facing holds. | Two Trails on opposite moving tips, scarlet to white, width 0.045, life 0.09 s during the quarter-turn every 5 s, medium | med
Lucky Cat | It already has the most readable face in the Epic row. Its plain gold oval looks unfinished. | Emboss one large paw print on the coin, deepen the red ear markings and raise the beckoning paw above the ear. Tilt the head toward the paw after each wave. | PE between paw and coin, 3 gold coin-shaped flecks per wave every 4 s, 0.09, 0.34 s, medium | med

Legendary

Oni Mask | The dark mane and face overlap at thumbnail size, hiding the aggressive expression. Fine gold curls compete with the eyebrows. | Pull both ivory horns outside the mane, widen the tooth gap and leave one diagonal gold repair across glossy red lacquer. Hold the mask nearly face-on. | PE at both nostrils, 5 vermilion embers per exhale every 4 s, 0.09–0.13, 0.36 s, followed by one gold glint on the repair, strong | high
Cherry Blossom Bonsai | The biggest flower cluster looks like a scoop of pink ice cream. Its plain rectangular pot takes up precious height. | Keep the growing pot shallow and make the twisted trunk visible through a large opening between three unequal flower clouds. Add one exposed branch with a single oversized blossom. | PE beneath the high branch, 5 pale rose petals in a diagonal gust every 5 s, 0.10–0.14, 0.70 s, medium | med
Koi Carp | The S-curve is valuable, but the flat bottom fin makes the fish look like a souvenir plaque. The light fins wash into the cream belly. | Lift the tail clear, bend the fish in depth and group scales into three red patches separated by pearl white. Make it jump once and hang at the top. | Trail across the moving tail, turquoise to clear, width 0.10, life 0.18 s, plus 4 ivory PE droplets at the turn every 4 s, 0.10, 0.30 s, medium | med
Katana | Only 4.6% of the slot shows color. This is the least convincing Legendary on any board. | Recompose the red and silver forms as a bold crossed display with a hanging gold cord and a wide diagonal gap. The visual test is a readable red X at 48 px, even with effects off. | PE at the crossing, 1 long white glint and 4 crimson petal flecks on an inspection tilt every 5 s, 0.10, 0.25 s, medium | high

Mythic

Samurai Armor | At 64 px its colored width is about 20 px. It loses to the Oni Mask and repeats the tall Spartan torso. | Widen the shoulders 25%, separate the gold crescent above the helmet and tuck a black lacquer face behind two bright eyes. Spread the lower red panels into a wide stance and keep the figure self-supporting. | Two short Beams along the crest engravings, pale gold, width 0.035 for 0.22 s, then 6 red PE embers from the shoulders, 0.10, 0.42 s every 5 s, strong | high
Miniature Temple | Each floor is equally dark and the tower feels empty. Its outline currently has less presence than the Epic Parthenon. | Push the roof corners outward, cut deep openings and put a large suspended gold bell in the middle story. Step the window colors from red below to amber at the top as the bell moves. | Three interior PointLights, one active at a time from bottom to top, amber, brightness 0.8, range 1.6, 0.22 s each every 6 s, then 4 gold PE flecks under the top roof, 0.08, 0.30 s, strong | high
Eastern Dragon | The dark looping body and the navy outline merge along the back. The pink pearl is too small to explain the pose. | Open one clean hole through the coil, lift the ivory whiskers away from the body and double the pearl’s visible area. Have the head follow it briefly before pulling the pearl against the chest. | A curved Beam from pearl to lower whisker, coral-white, width 0.045 tapering to 0.01 for 0.28 s, then 7 gold PE scales along the spine, 0.11, 0.45 s every 5 s, strong | high

Secret

Nine-Tailed Fox | The nine pale tails fuse into one cream flower and the white face disappears against it. Its nearest rival, the dragon, currently tells a clearer story. | Arrange the tails as three staggered groups of three with ink-red roots and honey tips, leaving a dark V behind both ears. On reveal open the three groups in sequence, turn the face toward camera and hold the final pose for a full second. | PE at the nine tips, one white-hot gold fleck per tip in three waves 0.12 s apart, 0.14, life 0.42 s, then 3 rose sparks on a single group every 6 s, strong | high

What players are likely to chase

These are art hypotheses. Test them with all income and rarity labels hidden, then repeat with the real economy visible.

First shop — Cool Fried Chicken gets the first laugh. Giant Gummy Bear is the first trophy. Put the chicken close enough to recognize in the tutorial and let the next shop window show a bear taller than the first box. Candy Machine is the backup because its payout can be acted out.

Middle street — Treasure Chest, Cursed Heart and T-Rex. The Chest is the clearest explanation of the game in a screenshot. The Heart is the pirate object another game is least likely to have. T-Rex is the first reward whose face should be nearly as big as the thief’s torso.

Late street — Pegasus, Cerberus, Black Hole, Eastern Dragon and Nine-Tailed Fox. Put different silhouettes in neighboring display slots. A player should be able to point out wings, three heads, a vortex, a coil and a fan of tails from the entrance. Solid Gold Toilet is the social surprise. Keep the more elegant fox as the route’s visible goal.

Weakest stock — Retire the sealed Mystery Bag, intact Greek Column and plain Campfire first if their redesigns fail. Follow with the flat Fossil and unmodified Rover. A gold recolor cannot explain why someone would risk a chase for a piece of scenery.

Where the designs collide

Sigma Drink and “67” Can need opposite proportions. Mystery Chips and Mystery Bag need clearly different opening states. Let only the pink packet contain an actual visible prize.
Emphasize glass and water on Ship in a Bottle, sails and wind on Pirate Galleon. Parrot and Kraken should share the same soft bevels as their neighboring miniatures.
Give the Stocking the teddy and the Gift Sack one big box. Keep the Ornament polished red and show a moving little world inside the Snow Globe.
Distinguish the three gold space items by a robot face, mirrored visor and rocket launch. Fallen Star, Zeus and Katana all need distinct outlines before more metal is applied.
Use a sweeping cape for Spartan Armor and wide shoulders with a masked face for Samurai Armor. Pegasus flies, the Trojan Horse opens, and the Reindeer strides. The rides should remain recognizable as black silhouettes.
Keep the Ringed Planet solid and use loose matter for the Black Hole. The cream fox and the cream-white Pegasus need opposite silhouettes, one grounded and spreading, one airborne and rising.

Cross-item rules

1. Give each tier a rhythm. Keep the item’s own colors for its effects. Use a short secondary accent to echo the Index rarity on reveal. Common uses neutral white and one contact tick. Uncommon uses mint #2FE08F and a double tick. Rare uses blue #2F9BFF and a three-spark payoff. Epic uses violet #A855F7 and one moving feature. Legendary uses gold #FFC21A and a recognizable gesture. Mythic uses red-rose #FF3B5C and a two-step transformation. Secret uses a pink-white finish and a silhouette that changes in stages. Leave Divine unused until there is an item with a stronger idea.

2. Make scale part of the prize. For the longest visible dimension, try 1.1–1.6 studs for Common, 1.5–2.0 for Uncommon, 1.8–2.4 for Rare, 2.2–2.9 for Epic, 2.6–3.3 for Legendary and 3.0–4.0 for Mythic or Secret. The starter bear and the lunging T-Rex are deliberate exceptions. Fit-test each pose with a 5-stud R15. Move a long item sideways or above a shoulder if it covers the player’s forward view.

3. Test every icon at 48 and 64 px without its name. Aim for 80–90% of the square on the long axis, a main readable detail at least 6 px wide at 48 px and a navy edge near 2 px. Keep a 2 px air gap between heads, horns or tail groups. On a white shelf check the reverse angle during escape. Use a ±15° idle turn for flat items that disappear edge-on.

4. Put the gesture on the object. A tongue of steam needs food, a Trail needs moving endpoints and a Beam needs a meaningful start and end. Keep effects at one focal point. No cosmetic geometry beneath or around an item. Use a brief reveal, one carry cue and a quieter shelf idle. Leave long quiet gaps and give duplicate items different start times.

5. Start with a phone budget of about 100 live collectible particles across the visible shop, with 140 for a reveal lasting under half a second. Target one shadowless PointLight, two active Trails and four short Beam segments at once. These are proposed budgets for collectibles only. Roblox documents up to 100 particles per second per emitter on mobile. That engine rate and the number alive across the scene are different quantities. Estimate live count as rate × mean lifetime plus overlapping bursts. Reduce overlapping screen area first.

6. Select effects locally. Give the player’s carried prize first priority, then the nearest inspected item. Within 12 studs run one featured item at full detail. At 12–30 studs halve optional bursts. Beyond that pause decorative emitters. Give each visible Black Hole its essential particles before allocating cosmetic effects. With six visible copies use one 27-particle version and five 10-particle versions, about 77 live. If many more can stack, profile that case and raise the minimum budget only if the device can sustain it.

7. Check the result in a six-player shop run on an actual low-end phone. Compare effects off, selected effects and the busiest possible shelf with identical cameras. As an initial target, keep the 95th-percentile frame time below 33.3 ms for a 30 fps target and the added collectible cost near 2 ms or less. Watch a 10-minute run. Verify that pickup, guard and box cues still read above the shelf effects.

8. Decide the expensive changes with one small test. Show ten players shuffled pairs for a second each. Compare the current bolt against the Parthenon, the fox against the dragon and the Black Hole against the planet. Ask which looks more expensive, then which they would steal. Try to get at least 8 of 10 correct rarity choices on each pair before calling the design clear. Treat this as a rapid design check. For real preference, compare display rates among owners at similar income, accounting for time since unlock.

PART 2 — THE TEN-ZONE STREET

Is Pirate Port too early?

Yes, in this particular sequence. Pirate Port and Christmas Village both offer four Commons, four Uncommons and four Rares. Speed rises from 3,000 to 100,000, about 33 times higher. The player goes from stealing an open chest and a cursed jewel to stealing ornaments. The next target needs a visible reason to train. A new rarity every single zone is optional. A new kind of prize is essential.

The closest comparison is Break and Steal an Egg. Its official loop combines breaking, escaping, earning at base and upgrading. Its documented street starts with Forest, Desert and Snowy, puts Candy before Ocean and Volcano, and reaches Galaxy and Planet X later. The first zone already has a standout Bear. Give Mini Mart one comparable early favorite and save the largest treasure silhouette for the first serious robbery.

Steal An Egg opens with familiar outdoor areas before introducing prehistoric, cosmic and mythical settings. Its Christmas World is a limited addition. Steal a Brainrot offers a different lesson. The Strawberry Elephant’s arrival has a recognizable event associated with it. For Steal a Shop, keep that recognition local to the item. Players across the shop should recognize the fox opening its tails without having their whole screen recolored.

Those are observed design patterns from the sources below. They do not prove any single route improves retention. The following order is my recommendation for this inventory and its production cost.

Proposed permanent order

1 | Mini Mart | Keep the quick first robbery and let the big bear give the player a reason to run again. | Common–Uncommon | Saturated wrappers, fruit faces and a clear red candy dispenser under bright supermarket lights.
2 | London Toy Street | Use the first speed upgrade to steal a toy that actually moves, from a marching corgi to a folding clock tower. | Common–Rare | Rain-blue shopfronts, scarlet enamel, brass keys, tall vertical clocks and toy wheels.
3 | Candyland | Scale up from a pocket toy to an edible building or pet before introducing serious treasure. | Uncommon–Rare | Mint, raspberry and cream, broad curves, pulled sugar and cutaway cake interiors.
4 | Pirate Port | Move from 2. Open the first overflowing chest and introduce the first Epic creature. | Uncommon–Epic | Dark timber, triangular sails, brass corners, turquoise cracks and one purple sea monster.
5 | Prehistoric Valley | Move from 4. A creature that looks ready to bite the carrier is a visible step up from a model ship. | Rare–Epic | Sun-baked ochre rock, green hides, ivory teeth, broad feet and giant heads.
6 | Space Station | Move from 5. The first Legendary in regular boxes breaks the rules of solid collectibles. | Rare–Legendary | Indigo negative space, ceramic white, lime glass and a single orange-violet vortex.
7 | Ancient Greece — Mount Olympus | Move from 6. Turn the first permanent Mythic into stolen weather and make the gods’ creatures larger than their relics. | Rare–Mythic | Open white sky, blue shadows, carved marble, ruby capes and a jagged flash.
8 | Atlantis | After the bright mountaintop, descend into a living treasury where an entire palace fits in a shell. | Epic–Mythic | Deep petrol blue, coral pink, pearl interiors, branching fans and translucent fins.
9 | Japan — Spirit Market | Move from 7. Make the fox the first zone-exclusive Secret in normal boxes and build the street around its changing silhouette. | Epic–Secret | Night lacquer, lantern red, blossom pink, tiled eaves and a white-gold tail fan.
10 | The Impossible Vault [NEW] | Finish with the ultimate heist. Everything inside is something a thief could never normally carry, from a city to the sun. | Legendary–Secret | Black cut stone, pale platinum, prismatic locks and solid treasures that unfold to expose impossible contents.

Implementation decisions

Keep the first seven speed requirements attached to their positions for the initial test, in order 0, 3k, 100k, 3M, 100M, 3B and 100B. Set the last three gates using actual income, upgrade prices and escape times. No new speed numbers are assumed. Watch whether the first Rare in London makes Candyland reachable before players learn to improve their speed.

Give adjacent zones with a shared rarity ceiling a reason to exist. At equal upgrade levels, try a target of 1.3× the previous zone’s gain in banked $/s per minute played. Sum the new income rates of all successfully returned items and divide by minutes spent on all attempts, including failed runs. Compare player medians within the same starting speed band. London to Candyland raises the floor, Pirates to Prehistory raises the floor again, and Greece to Atlantis makes large living prizes more common. Check this against time to the next upgrade before locking values.

Move Christmas Village to a holiday turnoff accessible from the hub after the first successful placement. Haunted Town uses the same slot in autumn. Keep both out of mandatory progression. Preserve all owned items and event Index entries year-round. Wait to build Castle, Viking and Egypt. Their armor, gold relics, horses and temples overlap Greece and Japan. The first reserve theme to bring back later is Castle if the lead prize is a transforming fortress.

For a live rollout, preserve owned IDs, earnings, discovery credit and prior access. Put the new ranges on future drops. When a current model changes tier, give the revised edition an unmistakable visual change and leave existing copies untouched. Let previous owners revisit moved shops through a return shortcut. Keep the existing street playable while London and Candyland are built. Test the first five shops on a separate route before moving the last three gates.

Drop rules for Part 3

Each permanent zone has ten featured picks. “Jackpot” marks one headliner. At 1–6, where Mythic exceeds the regular range, the tenth entry belongs to a separate return box unlocked once the player reaches Olympus and has banked a prize from that earlier shop. It never replaces a normal early drop. Scale its payout to its original shop’s best earning band and show that figure before the run. The Mythic designation rewards collection and presentation. If all Mythics share an income band, use the lowest Olympus Mythic payout once that band is unlocked instead.

From 7 onward the featured jackpot is inside the listed window. The Solid Gold Toilet remains a separate global Secret roll on every zone’s boxes. The Nine-Tailed Fox stays exclusive to Japan. Divine stays reserved. Event jackpots use event boxes and do not enter permanent pools.

PART 3 — FEATURED COLLECTIONS

1 — Mini Mart
Keep the starter stars. Give the two packet designs different endings.

Dubai Chocolate | Common | A snapped corner exposes a bright pistachio filling almost as thick as the bar.
"67" Can | Common | A fizzy little face throws both hands up when the player gets away.
Taped Banana | Common | A ridiculous piece of fruit wears a gold auction seal like a museum treasure.
Cool Fried Chicken | Common | The sunglasses slip, then the chicken catches them with a tiny shrug.
Mewing Watermelon | Common | The face turns to the player and strikes its one perfect pose.
Foil Pocket Monster | Common | The redesigned Mystery Bag reveals a grinning collectible still half inside its wrapper.
Rainbow Ice Cream | Common | The cherry almost falls off, then drops neatly back onto the top scoop.
Candy Machine | Uncommon | A single golden candy rolls toward the chute when the player collects earnings.
Giant Gummy Bear | Uncommon | The first trophy is almost half the height of the avatar and wobbles when banked.
Checkout King | Mythic | Return jackpot. A crowned cash register reveals a giant ruby, then spits out a receipt longer than its own body.

2 — London Toy Street
Wind-up curios, rain gear and tiny landmarks. Keep a second red bus out of the roster.

Teacup Mouse | Common | Two round ears appear above the tea before a tiny mouse pulls up a biscuit.
Runaway Bowler | Common | The hat scuttles across its own brim on two little patent shoes.
Puddle Duck | Common | A yellow duck snaps open a blue umbrella barely bigger than its beak.
Clockwork Pigeon | Common | A chunky tin bird guards a stolen gold chip in its beak.
Pocket Taxi | Uncommon | A glossy black cab pops both doors to reveal a red velvet back seat.
Royal Corgi | Uncommon | Short legs march under an absurdly tall ceremonial hat.
Telephone Box Surprise | Uncommon | The scarlet door opens just far enough for a white-gloved hand to wave.
Midnight Clock Tower | Rare | Two brass clock faces flip open and a little gold bird announces midnight.
Pocket Ferris Wheel | Rare | Alternating red and cream gondolas swing independently around a working toy wheel.
Crown Jewel Corgi | Mythic | Return jackpot. A tiny dog struggles out from under a huge jeweled crown, then wears it sideways.

3 — Candyland
Make impossible desserts here. Leave the packaged food, gummy bear and classic cone in Mini Mart.

Spring Macaron | Uncommon | Two pistachio shells spring apart to reveal a laughing cream center.
Marshmallow Twins | Uncommon | One toasted twin pulls the other back on a stretchy strand of sugar.
Licorice Snail | Uncommon | A glossy red coil unrolls just enough for the snail to peek out.
Doughnut Duck | Uncommon | A tiny duck kicks its feet from inside a strawberry-glazed doughnut.
Cotton Candy Sheep | Uncommon | A puff of cotton candy parts to reveal a tiny black face and gold bell.
Chocolate Fountain | Rare | Three glossy tiers pour toward one giant strawberry that turns slowly under the flow.
Birthday Cake Castle | Rare | A slice slides out to reveal six rainbow floors and a tiny royal room.
Sugar Glass Butterfly | Rare | Two translucent pink wings unfold from a striped candy stick.
Marshmallow Unicorn | Rare | A soft white foal tosses a twisted pastel mane twice the height of its horn.
Bonbon Parade | Mythic | Return jackpot. A huge wrapped sweet opens into a moving carousel of miniature sugar animals.

4 — Pirate Port
Build the first chest reveal around a large loose jewel. Let the sea creature outrank the treasure.

Captain’s Tricorn | Uncommon | The upgraded folded hat hides a ruby beneath a wide scarlet feather.
Singing Compass | Uncommon | The needle settles on a bright red gem and the brass lid snaps halfway shut.
Treasure Map | Uncommon | A torn corner unfolds to expose a raised red X over a glittering cave.
Pirate Parrot | Uncommon | One wing fans out to show a stolen coin hidden under the feathers.
Ship in a Bottle | Rare | The tiny sailboat climbs a wave that seems far too big for the bottle.
Treasure Chest | Rare | A fat sapphire leans over the lip of an open chest and almost falls out.
Pirate Galleon | Rare | Three sails fill in sequence and the flag snaps above a cabin full of light.
Cursed Heart | Epic | One blue fracture beats twice through a dark jewel captured by coral.
Kraken | Epic | Two tentacles rise above the head and pass a gold coin between them.
Ghost Admiral’s Flagship | Mythic | Return jackpot. Three torn sails unfurl from a skeletal black hull while the captain’s cabin lights up sea green.

5 — Prehistoric Valley
Let each more valuable creature do something a museum specimen cannot.

Split Ammonite | Rare | A dark rock opens around a pearly spiral with a single crystal chamber.
Hatching Dino Egg | Rare | A giant curious eye blinks through a crack, then retreats when the egg rocks.
Dino Skull | Rare | A fossil jaw clicks shut around a trapped piece of glittering amber.
Amber Mosquito | Rare | One outsized insect appears to shift inside a faceted honey-colored stone.
Sabertooth Tiger | Rare | A cub shows two comically long ivory fangs when it yawns.
Banking Pterodactyl | Rare | The animal banks over the player’s shoulder and flashes coral wing membranes.
Mammoth | Epic | A curled trunk throws powder over the animal’s thick dark fringe.
Triceratops | Epic | Three amber plates catch the light as the animal lowers its frill.
T-Rex | Epic | An enormous toothy head lunges forward before the little arms manage to follow.
Caldera Rex | Mythic | Return jackpot. Black volcanic plates part down its back and reveal a stream of molten amber with every roar.

6 — Space Station
Change the rules of weight. The best reward should be impossible to put in a box.

Golden Robot | Rare | A little survey robot opens the gold top of its head to let a tiny antenna salute.
Moon Crawler | Rare | The new rover lifts its front wheels one by one while its camera searches the shop.
Meteorite | Rare | A burnt crust slides aside to reveal a lime crystal growing in an orange seam.
Golden Space Suit | Rare | A dark visor turns mirror gold just as a white glove waves from inside the suit.
Golden Rocket | Rare | The wide red fins tuck in during a tiny launch that stops just short of escape.
Flying Saucer | Epic | A lime-eyed pilot leans over the controls as the silver hull tips toward the viewer.
Alien Specimen | Epic | A small alien presses one hand against a clear chamber while bubbles rise beside it.
Ringed Planet | Epic | Three mismatched moons pass in front of a striped orange world at different speeds.
Black Hole | Legendary | Three streams of hot particles visibly vanish into a black center even while the player is running.
Stolen Eclipse | Mythic | Return jackpot. Two sharply faceted miniature worlds slide past each other, revealing a blazing crescent of loose gold sparks between them.

7 — Ancient Greece, Mount Olympus
The first regular Mythic should look alive even when the owner stands still.

Storm Amphora | Rare | An indigo wave on ivory pottery ends at a tiny cloud escaping the open mouth.
Spartan Helmet | Rare | A tall crimson crest sweeps back to reveal a gleaming gold cheek and a mysterious dark interior.
Hermes' Winged Sandals | Rare | A pair of flying sandals tries to run away one foot at a time.
Athena's Shield | Epic | An embossed owl opens its amber eyes and lets one golden feather fall.
Medusa | Epic | Five little snakes wake up separately while their owner keeps a completely straight face.
Parthenon | Epic | At sunset a gold owl appears in the central doorway of the lapis-roofed temple.
Pegasus | Legendary | Raised hooves and one huge white wing make an unmistakable trophy even from the next shop.
Cerberus | Legendary | Three puppy heads disagree about which way to look before all three notice the player at once.
Trojan Horse | Legendary | Tiny pairs of eyes peek through a secret hatch in a wooden horse that rolls on gold wheels.
Zeus' Lightning Bolt | Mythic | Jackpot. One huge ivory zigzag splits into two blue-white branches and snaps shut in a shower of gold.

8 — Atlantis
Use living treasure, translucent fins and dark water colors to separate this from the pirate set.

Pearl Oyster | Epic | A ridged shell opens around a pearl almost as large as the shell itself.
Coral Turtle | Epic | A tiny branching coral garden sways on the turtle’s back as it paddles.
Lantern Jellyfish | Epic | A striped glass bell contracts and pulls long, uneven strands of blue light behind it.
Seahorse Courier | Epic | A curved little seahorse carries a sealed golden scroll in the curl of its tail.
Royal Diving Suit | Epic | Two fish peer through a copper porthole where the diver’s face should be.
Reef Shark | Legendary | A black-and-white shark turns to show a wrecked miniature crown caught between its teeth.
Mermaid’s Music Box | Legendary | A carved shell parts to reveal a pearl-haired singer turning inside a coral grotto.
Abyssal Submarine | Legendary | Three bright windows show a tiny crew following one enormous eye outside the glass.
Crown of the Tides | Legendary | Twin coral antlers open around one suspended black pearl that seems heavier than the crown.
Palace in a Pearl | Mythic | Jackpot. A black pearl splits open and an entire turquoise city unfolds upward from the shell.

9 — Japan, Spirit Market
Introduce the white fox as a rumor told by the cat, blossoms and pearl, then reveal all nine tails.

Folding Fan | Epic | One quick snap reveals a flowering branch across a cream paper sky.
Ramen Bowl | Epic | A steaming bundle of thick noodles stays impossibly suspended above red lacquer.
Lucky Cat | Epic | Its raised paw beckons a little gold coin up from the coin it already holds.
Oni Mask | Legendary | Embers escape from under the nose just before one repaired gold seam catches the light.
Cherry Blossom Bonsai | Legendary | A small gust exposes a twisting old trunk beneath three floating masses of pink flowers.
Koi Carp | Legendary | A pearl-white fish twists in the air with a fleeting blue wake behind its tail.
Samurai Armor | Mythic | The crescent on a wide, empty suit flashes first and two glowing eyes open underneath it.
Miniature Temple | Mythic | Each story wakes from the bottom upward before a hanging golden bell swings in the middle.
Eastern Dragon | Mythic | A dark dragon follows a bright pink pearl with its eyes, then folds a coil protectively around it.
Nine-Tailed Fox | Secret | Jackpot. Three waves of tails spread behind a perfectly still white fox until it fills the whole display.

10 — The Impossible Vault [NEW]
Every object has a recognizable outside and something impossibly valuable inside. Keep the two or three largest forms readable before showing any small detail.

Diamond Padlock | Legendary | The solid platinum lock turns sideways and reveals a cut diamond trapped inside its clear body.
Midnight Briefcase | Legendary | A black case opens and a tiny ruby panther stretches across its velvet lining, baring two diamond teeth.
City in a Gem | Legendary | A tilted emerald reveals a skyline through one broad cut face, then a miniature train crosses it.
Priceless Pocket Watch | Legendary | The watch opens to reveal two waterfalls of gold dust moving in opposite directions.
Storm Safe | Mythic | A square vault door swings outward and a thundercloud tries to squeeze through the gap, sending thin blue sparks between the hinges.
The Last Banknote | Mythic | One giant iridescent bill folds itself into a three-dimensional platinum crown.
Hourglass of Tomorrow | Mythic | Sand climbs upward and rebuilds a shattered sapphire in the upper chamber.
Vault Whale | Mythic | A dark enamel whale opens its enormous mouth to reveal rows of tiny, brightly lit safe doors.
World Key | Mythic | The teeth of a giant crystal key unfold into little green continents around a deep-blue sapphire.
The Stolen Sun | Secret | Jackpot. Four black vault doors slide apart around a jagged white-gold crystal, and the escaping sparks stop abruptly when it locks again.

Optional event collections

Christmas Village — winter side street
Use the original twelve throughout the event. These eight featured slots include one new prize.

Stuffed Stocking | Common | A little teddy bear clings to the cuff and peers out after the escape.
Golden Bell | Common | A red bow jumps every time its heavy brass clapper swings.
Snow Globe | Uncommon | A snow shower settles over a tiny red-roofed village that almost fills the glass.
Nutcracker | Uncommon | A solemn little guard clicks two enormous teeth together.
Gift Sack | Uncommon | One green box keeps trying to work its way out of the velvet bag.
Golden Reindeer | Rare | Tall branched antlers and a lifted knee frame one flashing ruby bell.
Santa's Sleigh | Rare | A giant striped parcel teeters in the back as two icy wakes follow the runners.
Midnight Express | Mythic | Event jackpot. A red toy locomotive unfolds a second carriage containing a bright miniature Christmas tree.

Haunted Town — autumn side street
Keep the scares playful and keep the purple-green palette out of the winter set.

Sneezing Pumpkin | Common | A carved grin sneezes out a handful of toasted seeds.
Sheet Ghost | Common | The ghost floats just high enough to reveal two tiny striped socks.
Sleepy Bat | Uncommon | A round bat unwraps one wing to see who is carrying it.
Witch Hat | Uncommon | The crooked brim tips to reveal a startled black kitten.
Bubble Cauldron | Rare | One bright green bubble rises with a grinning face and pops above the rim.
Haunted Clock | Rare | A little ghost misses the hour, then rushes through two swinging doors.
Walking Manor | Epic | A crooked townhouse lifts its skirts of ivy and takes three steps on tiny feet.
Pumpkin Coach | Mythic | Event jackpot. A grinning pumpkin opens into a velvet carriage with a spectral pony leaning out of the window.

Web sources

I checked the official game descriptions for the core loops and used game guides for particular routes and rewards. Guide coverage changes with updates, so the comparisons use examples the guides actually document. Technical settings and proposed budgets are my own unless labeled as Roblox limits.

Break and Steal an Egg — Roblox | https://www.roblox.com/games/114326934417838/Break-and-Steal-an-Egg | The developer describes the closest break, steal, escape, earn, upgrade and collect loop.
Break and Steal an Egg Zones and Recommended Speed by Area — Bloxodes | https://bloxodes.com/articles/break-and-steal-an-egg-zones | The illustrated route places familiar biomes first, Candy before Ocean and Volcano, then Galaxy and Planet X farther down the road.
Break and Steal an Egg Guide, All Pets in Every Biome — GAMES.GG | https://games.gg/roblox/guides/break-and-steal-an-egg-all-pets/ | The starter Forest already has a high-value Bear. Later biomes introduce larger rewards.
Steal An Egg — Roblox | https://www.roblox.com/games/107778070777162/Steal-An-Egg | The developer ties speed training to stealing, collecting sizes and mutations, and earning from pets.
Steal an Egg All Eggs and Pets List — GAMES.GG | https://games.gg/roblox/guides/steal-an-egg-all-eggs-pets-and-income-rates/ | Familiar early environments give way to cosmic and mythic settings. Christmas World appears as a limited addition.
Steal a Brainrot — Roblox | https://www.roblox.com/games/109983668079237/Steal-a-Brainrot | The core loop emphasizes buying, theft, income and rebirth. That makes the value of other players’ collections important.
Strawberry Elephant Steal a Brainrot — GAMES.GG | https://games.gg/steal-a-brainrot/guides/strawberry-elephant-steal-a-brainrot-income-how-to-get/ | A recognizable rare spawn can have an event of its own. The local fox reveal adapts that idea to a crowded shop.
Steal a Brainrot Base Skins and How to Get Them — Beebom | https://beebom.com/steal-a-brainrot-base-skins/ | Seasonal and collection-linked display rewards provide a reason to show progress after an event.
Particle emitters — Roblox Creator Hub | https://create.roblox.com/docs/effects/particle-emitters | Attachment positioning, rate, size, lifetime, blending, overlap cost and the documented mobile emission rate.
ParticleEmitter — Roblox Creator Hub | https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter | LockedToPart, EmissionDirection, Speed, RotSpeed and manual Emit bursts.
Beams — Roblox Creator Hub | https://create.roblox.com/docs/effects/beams | Two attachment endpoints and curve controls for a short crack or moving energy connection.
Trails — Roblox Creator Hub | https://create.roblox.com/docs/effects/trails | A moving pair of attachments gives a short, controllable path behind an object.
PointLight — Roblox Creator Hub | https://create.roblox.com/docs/reference/engine/classes/PointLight | Brightness and range controls for brief local illumination.
Improve performance — Roblox Creator Hub | https://create.roblox.com/docs/performance-optimization/improve | Particle property changes, transparent layers and active lights need deliberate limits.
[cut off here: this tool result is too long to check for sensitive data, so what follows is left out. Read a smaller part.]
