Part 1 – Setup and first request

1. Run peek.dart twice with the seed. Are the three people the same? Remove the seed and run twice more. What changed, and why does a seed matter for paging and tests?

With seed=lab12 the same three people came back both times. Without a seed every run gave different people. A seed makes the random generator start from the same point, so the result is repeatable. For paging this means page 2 with the same seed always continues page 1; without a seed, page 2 would be a new random set that has nothing to do with page 1. For tests it means the data is predictable.

2. In people.json: an object nested two levels deep, a number sent as a string, a unique id.

Nested two levels deep: location.coordinates (inside results[i], then location, then coordinates).
Number sent as a string: location.coordinates.latitude and longitude (for example "-69.8246").
Unique id: login.uuid.

3. results=20 with nat=us,gb,nl: runtimeType of every postcode.

I saw both String and int. (TODO: write which nationalities gave which type, for example GB/NL = String, US = int.) One field with two types is why the model uses postcode.toString().

4. Does gender=female work together with a seed?

TODO: write what you saw (are all people female? are they the same people on every run?).

5. info has no total. What does that mean for a Load more button?

The app cannot know how many people exist or which page is the last one. So Load more must always stay available and simply request the next page; it can never be hidden because "everything is loaded".