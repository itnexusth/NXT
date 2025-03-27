tableextension 60002 "NXT Item Journal Line" extends "Item Journal Line"
{
    fields
    {
        // Add changes to table fields 
        field(60000; "NXT Yield %"; Decimal)
        {
            Caption = 'NXT Yield %';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(60001; "NXT Costing Method"; Enum "Costing Method")
        {
            Caption = 'NXT Costing Method';
        }
        field(60002; "NXT Tab Document Line No."; Integer)
        {
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(60003; "NXT Sold Quantity"; Decimal)
        {
            Caption = 'Quantity Sold';
            DataClassification = ToBeClassified;
        }
        field(60004; "NXT Unsold Quantity"; Decimal)
        {
            Caption = 'Unsold Quantity';
            DataClassification = ToBeClassified;
        }
        field(60005; "NXT Consignment"; Boolean)
        {
            Caption = 'NXT Consignment';
            DataClassification = ToBeClassified;
        }

        field(60006; "NXT Document Line No."; Integer)
        {
            Caption = 'NXT Document Line No.';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(60007; "NXT Base Unit of Measure"; Code[10])
        {
            Caption = 'NXT Base Unit of Measure';
            DataClassification = CustomerContent;
            TableRelation = "Unit of Measure";
            Editable = false;
        }

        // Customize...Edit By TP as 25-10-2024 ASB2410-0446
        field(60008; "NXT Unit Price"; Decimal)
        {
            Caption = 'Unit Price';
            DataClassification = CustomerContent;
        }
        //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
        field(60009; "NXT Return Case"; Code[20])
        {
            TableRelation = "NXT Return Cases"."NXT Code";
            DataClassification = ToBeClassified;
        }
        //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
        //Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574
        field(60010; "NXT Production"; Boolean)
        {
            DataClassification = SystemMetadata;
        }
        //Customize BW.WW LEK Wannarat 02-01-2025 ASB2411-0574

        //Customize By Mongkol.T Case ASB2503-0226
        field(60100; "NXT Quantity KG"; Decimal)
        {
            DataClassification = ToBeClassified;
            Editable = false;
            DecimalPlaces = 0 : 5;
        }
        //Customize By Mongkol.T Case ASB2503-0226


        //## Modify Standard Field
        modify("Item No.")
        {
            trigger OnAfterValidate()
            var
                lRecItem: Record Item;
            begin
                if lRecItem.Get(Rec."Item No.") then
                    "NXT Costing Method" := lRecItem."Costing Method"
                else
                    clear("NXT Costing Method");
            end;
        }
        //## End Modify Standard Field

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