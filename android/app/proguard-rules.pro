# Add project-specific R8 rules here. Plugins ship their own consumer rules.

# Room instantiates generated *_Impl classes reflectively (WorkManager, pulled
# in by play-services-ads). Without these, R8 strips WorkDatabase_Impl and the
# release build crashes at startup in androidx.startup.InitializationProvider.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.** { *; }
-keep class androidx.room.** { *; }
-dontwarn androidx.room.paging.**
