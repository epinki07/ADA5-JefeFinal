# Final rubric verification

Starting commit: `b87d93b`. Source: [official assignment](https://proyecto-integrador-font-mobile-26-3.netlify.app/).

Check the visible Rive celebration, Spanish voice queries, live assistant responses to both rubric examples, Android build, evidence package and actual commit dates.

The original market project's July 14 seed (`c3218e0`, `src/main/resources/data.sql`) already contained fruit and vegetables, dairy and bakery products. The final PostgreSQL seed retains those categories and all four original products.

The Android API 36 emulator ran the Flutter app against Spring Boot, an isolated PostgreSQL database, Firebase Auth Emulator and llama.cpp b12855 with Gemma 3 1B Q4_K_M. The catalog returned ten public Supabase image URLs. The downloaded bolillo photo returned HTTP 200 and matched the seed image byte for byte.

The mobile assistant returned the bolillo at MXN 7 and three in-stock recommendations at MXN 12, 14 and 28. All four prices match the live catalog. The mobile recording shows the LottieFiles loading animation and both exchanges. The local inference option sends neither catalog nor questions off the demonstration computer.

Flutter passed 16 tests. Spring Boot passed all 20 tests on a fresh execution. The Android ARM64 debug build succeeded. Flutter reported informational Material import deprecations on the installed SDK. At the end of November 29 the real Google account selection and the third work date were open. Both were verified on November 30. [Delivery log](14-delivery-verification.md)
