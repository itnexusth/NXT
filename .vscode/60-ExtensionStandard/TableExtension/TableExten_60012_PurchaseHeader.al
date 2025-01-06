tableextension 60012 "NXT Purchase Header" extends "Purchase Header"
{
    fields
    {
        // Add changes to table fields here
        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
        field(60000; "NXT Shipping to Address"; Code[10])
        {
            Caption = 'Shipping to / สถานที่จัดส่ง';
            DataClassification = ToBeClassified;
            TableRelation = "NXT Shipping to Address";
        }
        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0021
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}