# Week 6, Day 4 Daily Challenge: Advanced Filtering in Excel

File: `Dino File Filtered.xlsx`. It has three sheets with the same 28 dinosaurs, each with AutoFilter switched on.

## Part 1: Small Cretaceous non-carnivores (4 dinosaurs)

| Column | Filter |
|---|---|
| Period | equals Cretaceous |
| Diet | does not equal carnivore |
| Height (m) | less than 2 |
| Mass kg | 10 or more and 100 or less |

| Name | Diet | Height (m) | Mass (kg) |
|---|---|---|---|
| Hypsilophodon | herbivore | 0.8 | 50 |
| Orodromeus | herbivore | 1 | 50 |
| Oviraptor | omnivore | 0.8 | 20 |
| Psittacosaurus | herbivore | 1 | 50 |

## Part 2: Longest Jurassic dinosaurs (4 dinosaurs)

| Column | Filter |
|---|---|
| Period | equals Jurassic |
| Length (m) | Top 10 filter set to Top 50 Percent |

| Name | Length (m) |
|---|---|
| Diplodocus | 26 |
| Camarasaurus | 18 |
| Allosaurus | 12 |
| Tuojiangosaurus | 7 |

Excel works out the top 50% from the whole Length column (cutoff 7 m), not only from the Jurassic rows. That is why 4 of the 5 Jurassic dinosaurs remain. Compsognathus (1 m) is removed.

## Part 3: Bird-hipped dinosaurs with "tooth" in the name's meaning (2 dinosaurs)

| Column | Filter |
|---|---|
| Hip Type | equals bird |
| Meaning of Name | contains "tooth" |

| Name | Meaning |
|---|---|
| Hypsilophodon | high-ridge tooth |
| Iguanodon | iguana tooth |

Troodon ("wounding tooth") is excluded because it is lizard-hipped.
