tableextension 60010 "NXT Transfer Shipment Header" extends "Transfer Shipment Header"
{
    fields
    {
        // Customize...Edit By TP as 24-04-2024 ASB2410-0373
        // NXT Transfer to Customer No.
        field(60000; "NXT Transfer to Customer No."; Code[20])
        {
            DataClassification = ToBeClassified;
        }

        // NXT Customer Name
        field(60001; "NXT Customer Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

        // NXT Customer Address
        field(60002; "NXT Customer Address"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

        // NXT Customer Address 2
        field(60003; "NXT Customer Address 2"; Text[50])
        {
            DataClassification = ToBeClassified;
        }

        // NXT Customer City
        field(60004; "NXT Customer City"; Text[30])
        {
            DataClassification = ToBeClassified;
        }

        // NXT Customer Post Code
        field(60005; "NXT Customer Post Code"; Text[20])
        {
            DataClassification = ToBeClassified;
        }

        // NXT Head Office
        field(60006; "NXT Head Office"; Boolean)
        {
            DataClassification = ToBeClassified;
        }

        // NXT Branch Code
        field(60007; "NXT Branch Code"; Text[5])
        {
            DataClassification = ToBeClassified;
        }
    }



    var
        myInt: Integer;
}