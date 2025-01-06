tableextension 60020 "NXT Return Receipt Line" extends "Return Receipt Line"
{
    fields
    {
        // Add changes to table fields here
        // Customize...Edit By TP as 15-10-2024 ASB2410-0249
        field(60000; "NXT Select to Report"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

        // Customize...Edit By TP as 29-10-2024 ASB2410-0487
        field(60001; "NXT Transfer Order"; Code[20])
        {
            // Editable = false;
            Caption = 'NXT Transfer Order';
            DataClassification = ToBeClassified;
        }
        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
        field(60003; "NXT Update Qty to Ship"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
        field(60004; "NXT User Update Qty. to Ship"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        //Customize BW.WW LEK Wannarat 02-12-2024 ASB2412-0020
        //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
        field(60005; "NXT Return Case"; Code[20])
        {
            TableRelation = "NXT Return Cases"."NXT Code";
            DataClassification = ToBeClassified;
        }
        //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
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