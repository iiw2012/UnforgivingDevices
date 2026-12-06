;/  File: UD_ModOutcome_AddItem
    Adds item(s) to wearer inventory
    
    NameFull: Add Item

    Parameters in DataStr (indices relative to DataStrOffset property):
        [+0]    Int         (optional) Minimum number of items
                            Default value: 1
                        
        [+1]    Int         (optional) Maximum number of items
                            Default value: [+0]
                        
        [+2]    Int         (optional) Equip item (i.e. drink potion)
                            Default value: 0 (False)

    Form arguments:
        Form2               Single item (or leveled item) to add or FormList with items.
        
        Form3               Single item (or leveled item) to add or FormList with items.

    Example:
        DataStr = ,,,,,,,,1         
        DataForm4 = <Lockpick>          Adds 1 lockpick to inventory

        DataStr = ,,,,,,,0,0,1         
        DataForm4 = <Health Potion>     Forces to drink health potion from inventory (if it exists)
/;
Scriptname UD_ModOutcome_AddItem extends UD_ModOutcome

import UnforgivingDevicesMain
import UD_Native

;/  Group: Overrides
===========================================================================================
===========================================================================================
===========================================================================================
/;

Function Outcome(UD_Modifier_Combo akModifier, UD_CustomDevice_RenderScript akDevice, String asDataStr, Form akForm2, Form akForm3)

    Form loc_item = UD_Modifier.GetRandomForm(akForm2, akForm3)
    If loc_item
        Int loc_min     = GetParamInt(akModifier, akDevice, asDataStr, 0, 1,          "Output")
        Int loc_max     = GetParamInt(akModifier, akDevice, asDataStr, 1, loc_min,    "Output")
        Bool loc_use    = GetParamBln(akModifier, akDevice, asDataStr, 2, False)
        Actor loc_wearer = akDevice.GetWearer()
        Int loc_count = RandomInt(loc_min, loc_max)
        
        If loc_count == 0 && loc_wearer.GetItemCount(loc_item) == 0
        ; can't use absent item
            loc_use = False
        EndIf
        
        If RandomFloat(0.0, 100.0) < 100.0 * akModifier.MultVerboseness
            If loc_use
                PrintNotification(akDevice, ;/changed/; "and forced %obj% to use an item.")
            Else
                PrintNotification(akDevice, ;/changed/; "and placed new item in %poss% bag.")
            EndIf
        EndIf
        
        If (loc_item As LeveledItem) != None && loc_use
            loc_wearer.EquipItem(loc_item)
        Else
            loc_wearer.AddItem(loc_item, loc_count)
            If loc_use
                loc_wearer.EquipItem(loc_item)
            EndIf
        EndIf
    Endif
    
EndFunction

;/  Group: User Interface
===========================================================================================
===========================================================================================
===========================================================================================
/;
String Function GetParamsTableRows(UD_Modifier_Combo akModifier, UD_CustomDevice_RenderScript akDevice, String asDataStr, Form akForm2, Form akForm3)
    String loc_res = ""
    Int loc_min     = GetParamInt(akModifier, akDevice, asDataStr, 0, 1,          "Output")
    Int loc_max     = GetParamInt(akModifier, akDevice, asDataStr, 1, loc_min,    "Output")
    Bool loc_use    = GetParamBln(akModifier, akDevice, asDataStr, 2, False)

    loc_res += UDmain.UDMTF.TableRowDetails("Number of items:", loc_min + " - " + loc_max)
    loc_res += UDmain.UDMTF.TableRowDetails("Instant use:", InlineIfStr(loc_use, "True", "False"))
    If akForm2
        loc_res += akModifier.PrintFormListSelectionDetails(akForm2, "R")
    EndIf
    If akForm3
        loc_res += akModifier.PrintFormListSelectionDetails(akForm3, "R")
    EndIf
    Return loc_res
EndFunction