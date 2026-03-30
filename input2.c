#include <stdio.h>
முழுஎண் main() {
    முழுஎண் status = உண்மை;
    முழுஎண் user_val;
    
    பதிப்பி("Please enter a threshold value");
    உள்ளீடு("%d", &user_val);
    
    என்றால் (user_val >= 100) {
        status = உண்மை;
    } இல்லையென்றால் {
        status = பொய்;
    }
    
    பதிப்பி("Conditionals Evaluated Successfully");
    திரும்பு 0;
}