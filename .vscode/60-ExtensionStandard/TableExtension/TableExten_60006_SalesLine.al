tableextension 60006 "NXT Sales Line" extends "Sales Line"
{
    fields
    {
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
        field(60006; "NXT Sell-to Customer Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(60007; "NXT Status"; Enum "Sales Document Status")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Sales Header".Status where("Document Type" = field("Document Type"),
                                                            "No." = field("Document No.")));
        }
        //Customize BW.WW LEK Wannarat 07-01-2025 ASB2501-0052
        modify("Sell-to Customer No.")
        {
            trigger OnBeforeValidate()
            var
                LCustomer: Record Customer;
            begin
                LCustomer.Reset();
                LCustomer.SetFilter("No.", '%1', Rec."Sell-to Customer No.");
                if LCustomer.FindFirst() then begin
                    Rec."NXT Sell-to Customer Name" := LCustomer.Name;
                end;
            end;
        }
        modify("Price description")
        {
            Caption = 'Remark';
        }
        //Customize BW.WW LEK Wannarat 07-01-2025 ASB2501-0052

        //Customize By Mongkol.T WCB2502-0038
        field(60008; "NXT_Ship to Name"; Text[250])
        {
            Caption = 'Ship-to Name';
            FieldClass = FlowField;
            CalcFormula = lookup("Sales Header"."Ship-to Name" where("Document Type" = field("Document Type"),
                                                            "No." = field("Document No.")));
        }
        //Customize By Mongkol.T WCB2502-0038
    }

    var
        myInt: Integer;
}