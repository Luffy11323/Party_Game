using System.Collections.Generic;
using PartyGame.Core;

namespace PartyGame.Data
{
    public static class PartyContentBank
    {
        public static readonly (string Location, VibeTier Tier)[] SpyLocations =
        {
            ("Space Station", VibeTier.Chill),
            ("Underwater Submarine", VibeTier.Chill),
            ("Airport Security", VibeTier.Chill),
            ("Movie Theater", VibeTier.Chill),
            ("Amusement Park", VibeTier.Chill),
            ("Hospital ER", VibeTier.Chill),
            ("School Cafeteria", VibeTier.Chill),
            ("Cruise Ship", VibeTier.Chill),
            ("Pirate Ship", VibeTier.Chill),
            ("Museum Heist", VibeTier.Chill),
            ("Haunted Mansion", VibeTier.Chaotic),
            ("Reality TV Set", VibeTier.Chaotic),
            ("Karaoke Bar", VibeTier.Chaotic),
            ("Wedding Reception", VibeTier.Chaotic),
            ("DMV Waiting Room", VibeTier.Chaotic),
            ("Tattoo Parlor", VibeTier.Chaotic),
            ("Escape Room", VibeTier.Chaotic),
            ("VIP Backstage", VibeTier.Chaotic),
            ("Food Truck Festival", VibeTier.Chaotic),
            ("Ski Resort Lodge", VibeTier.Chaotic),
            ("Secret Underground Bunker", VibeTier.LateNight),
            ("Midnight Rooftop Party", VibeTier.LateNight),
            ("Casino High-Roller Table", VibeTier.LateNight),
            ("Private Jet", VibeTier.LateNight),
            ("Mystery Yacht", VibeTier.LateNight),
            ("Neon Arcade Club", VibeTier.LateNight),
            ("Desert Mirage Camp", VibeTier.LateNight),
            ("Penthouse Afterparty", VibeTier.LateNight),
            ("24-Hour Diner at 3 AM", VibeTier.LateNight),
            ("Secret Masquerade Ball", VibeTier.LateNight)
        };

        public static readonly WyrPrompt[] WyrPrompts =
        {
            new WyrPrompt { OptionA = "Always have to whisper", OptionB = "Always have to shout", Tier = VibeTier.Chill },
            new WyrPrompt { OptionA = "Live without music forever", OptionB = "Live without movies forever", Tier = VibeTier.Chill },
            new WyrPrompt { OptionA = "Speak every language fluently", OptionB = "Talk to animals", Tier = VibeTier.Chill },
            new WyrPrompt { OptionA = "Free flights for life", OptionB = "Free restaurants for life", Tier = VibeTier.Chill },
            new WyrPrompt { OptionA = "Time travel to the past", OptionB = "Time travel to the future", Tier = VibeTier.Chill },
            new WyrPrompt { OptionA = "Have a rewind button for life", OptionB = "Have a pause button for life", Tier = VibeTier.Chill },
            new WyrPrompt { OptionA = "Never wait in traffic again", OptionB = "Never wait in a line again", Tier = VibeTier.Chill },
            new WyrPrompt { OptionA = "Read everyone's mind", OptionB = "Be invisible whenever you want", Tier = VibeTier.Chill },

            new WyrPrompt { OptionA = "Send a risky text to your boss", OptionB = "Show your last 5 photos to this group", Tier = VibeTier.Chaotic },
            new WyrPrompt { OptionA = "Only eat spicy food for a year", OptionB = "Only eat cold food for a year", Tier = VibeTier.Chaotic },
            new WyrPrompt { OptionA = "Swap phones with the person on your left", OptionB = "Let the group post 1 story on your account", Tier = VibeTier.Chaotic },
            new WyrPrompt { OptionA = "Have your search history read aloud", OptionB = "Have your screen time shown on a billboard", Tier = VibeTier.Chaotic },
            new WyrPrompt { OptionA = "Wear a tuxedo to the beach", OptionB = "Wear pajamas to a job interview", Tier = VibeTier.Chaotic },
            new WyrPrompt { OptionA = "Accidentally like an ex's photo from 2019", OptionB = "Wave back at someone waving behind you", Tier = VibeTier.Chaotic },
            new WyrPrompt { OptionA = "Give up your phone for 30 days", OptionB = "Give up hot showers for 30 days", Tier = VibeTier.Chaotic },

            new WyrPrompt { OptionA = "Know the exact date you'll become rich", OptionB = "Know who secretly has a crush on you", Tier = VibeTier.LateNight },
            new WyrPrompt { OptionA = "Relive your best night ever", OptionB = "Erase your most embarrassing memory", Tier = VibeTier.LateNight },
            new WyrPrompt { OptionA = "Always know when someone is lying", OptionB = "Always get away with every lie", Tier = VibeTier.LateNight },
            new WyrPrompt { OptionA = "Date someone 10/10 funny, 4/10 looks", OptionB = "Date someone 10/10 looks, 0/10 humor", Tier = VibeTier.LateNight },
            new WyrPrompt { OptionA = "Confess your biggest secret to 1 friend", OptionB = "Keep it forever and lose $1,000", Tier = VibeTier.LateNight }
        };

        public static readonly TextPrompt[] NhiePrompts =
        {
            new TextPrompt { Text = "Never have I ever laughed at the worst possible moment.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Never have I ever pretended to know a song's lyrics.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Never have I ever walked into a glass door.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Never have I ever waved at someone who wasn't waving at me.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Never have I ever forgotten someone's name right after hearing it.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Never have I ever eaten food off the floor (5-second rule).", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Never have I ever stayed up until sunrise talking.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Never have I ever blamed a fart on someone else.", Tier = VibeTier.Chill },

            new TextPrompt { Text = "Never have I ever stalked someone's profile and accidentally liked a post.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Never have I ever sent a screenshot of a chat to the wrong person.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Never have I ever faked being sick to skip plans.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Never have I ever ghosted someone and pretended I was busy.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Never have I ever snooped through someone else's phone.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Never have I ever lied about why I was late.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Never have I ever cried over a movie or TV show.", Tier = VibeTier.Chaotic },

            new TextPrompt { Text = "Never have I ever had a crush on someone in this room.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Never have I ever texted an ex after midnight.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Never have I ever kept a secret that could start drama right now.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Never have I ever fallen for someone I promised I wouldn't.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Never have I ever wished I could redo a whole relationship.", Tier = VibeTier.LateNight }
        };

        public static readonly TextPrompt[] TruthPrompts =
        {
            new TextPrompt { Text = "What is the most embarrassing thing in your search history?", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Who in this room would survive longest in a zombie apocalypse?", Tier = VibeTier.Chill },
            new TextPrompt { Text = "What's a weird talent nobody here knows you have?", Tier = VibeTier.Chill },
            new TextPrompt { Text = "What's the pettiest reason you ever stopped talking to someone?", Tier = VibeTier.Chill },
            new TextPrompt { Text = "If you had to delete all apps except 3, which 3 stay?", Tier = VibeTier.Chill },

            new TextPrompt { Text = "Read the last text message you sent out loud!", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Who in this room do you trust the least with a secret?", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "What's the biggest lie you told your parents?", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Show your screen time report to the group right now.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "What's the most chaotic impulse purchase you've ever made?", Tier = VibeTier.Chaotic },

            new TextPrompt { Text = "Who was your very first crush, and what happened?", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "What's one thing you've never told anyone in this room?", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "If you had to rate your current love life 1-10, what is it and why?", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "What is your biggest relationship red flag?", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Who in this group would you call at 3 AM in a crisis?", Tier = VibeTier.LateNight }
        };

        public static readonly TextPrompt[] DarePrompts =
        {
            new TextPrompt { Text = "Do your best impression of another player in the room!", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Speak in a dramatic movie trailer voice until your next turn.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Balance a spoon or bottle on your nose for 10 seconds.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Let the group choose a funny nickname for you for the rest of the game.", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Sing the chorus of your favorite song right now.", Tier = VibeTier.Chill },

            new TextPrompt { Text = "Let the person to your right send a harmless emoji to anyone in your contacts.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Show the 4th photo in your camera roll to everyone.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Do 15 squats while reciting the alphabet backwards.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Call a friend and say 'I need to tell you something' then hang up.", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Swap one piece of clothing or accessory with the player across from you.", Tier = VibeTier.Chaotic },

            new TextPrompt { Text = "Give a 20-second honest compliment to every person in the room.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Let the group look at your top 3 most-used emojis and guess why.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Post 'Thinking about you...' on your close friends story for 5 minutes.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Share your most unpopular opinion and defend it for 30 seconds.", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Hold eye contact with the person opposite you for 20 seconds without laughing.", Tier = VibeTier.LateNight }
        };

        public static readonly TextPrompt[] BombPrompts =
        {
            new TextPrompt { Text = "Name 3 pizza toppings in 5 seconds!", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Name 3 countries starting with 'S' in 5 seconds!", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Name 3 superhero movies in 5 seconds!", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Name 3 things in a fridge in 5 seconds!", Tier = VibeTier.Chill },
            new TextPrompt { Text = "Name 3 dog breeds in 5 seconds!", Tier = VibeTier.Chill },

            new TextPrompt { Text = "Name 3 excuses for being late in 5 seconds!", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Name 3 things you shouldn't say on a first date in 5 seconds!", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Name 3 apps you check before bed in 5 seconds!", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Name 3 ways to annoy your roommate in 5 seconds!", Tier = VibeTier.Chaotic },
            new TextPrompt { Text = "Name 3 things in your pocket/bag right now in 5 seconds!", Tier = VibeTier.Chaotic },

            new TextPrompt { Text = "Name 3 relationship red flags in 5 seconds!", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Name 3 things people lie about on dating apps in 5 seconds!", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Name 3 3-AM snacks in 5 seconds!", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Name 3 songs for a midnight drive in 5 seconds!", Tier = VibeTier.LateNight },
            new TextPrompt { Text = "Name 3 secrets people keep in 5 seconds!", Tier = VibeTier.LateNight }
        };
    }
}
