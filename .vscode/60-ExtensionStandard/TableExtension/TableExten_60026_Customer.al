tableextension 60026 NXT_Customer extends Customer
{
    fields
    {
        //Customize BW.Mongkol 06-01-2025 Onsite support Golive
        field(60000; "NXT_Search Name"; Code[100])
        {
            Caption = 'Search Name';
        }
        //Customize BW.Mongkol 06-01-2025 Onsite support Golive
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        //Customize BW.Mongkol 06-01-2025 Onsite support Golive
        addlast(DropDown; "NXT_Search Name")
        {
        }
        addlast(Brick; "NXT_Search Name")
        { }
        //Customize BW.Mongkol 06-01-2025 Onsite support Golive
    }


    var
        myInt: Integer;
}