tableextension 60005 "NXT Transfer Header" extends "Transfer Header"
{
    fields
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0239
        // NXT Transfer to Customer No.
        field(60000; "NXT Transfer to Customer No."; Code[20])
        {
            TableRelation = Customer;
            DataClassification = ToBeClassified;

            trigger OnValidate()
            var
                lCustomer: Record Customer;
            begin
                if "NXT Transfer to Customer No." = '' then begin
                    Clear("NXT Customer Name");
                    Clear("NXT Customer Address");
                    Clear("NXT Customer Address 2");
                    Clear("NXT Customer City");
                    Clear("NXT Customer Post Code");
                    Clear("NXT Head Office");
                    Clear("NXT Branch Code");
                end;

                lCustomer.Reset();
                lCustomer.SetFilter("No.", '%1', Rec."NXT Transfer to Customer No.");
                if lCustomer.FindFirst() then begin
                    "NXT Customer Name" := lCustomer.Name;
                    "NXT Customer Address" := lCustomer.Address;
                    "NXT Customer Address 2" := lCustomer."Address 2";
                    "NXT Customer City" := lCustomer.City;
                    "NXT Customer Post Code" := lCustomer."Post Code";
                    "NXT Head Office" := lCustomer."BWK Head Office";
                    "NXT Branch Code" := lCustomer."BWK Branch Code";
                end;
            end;
        }

        // NXT Customer Name
        field(60001; "NXT Customer Name"; Text[100])
        {
            Editable = false; // Customize...Edit By TP as 30-10-2024 ASB2410-0484
            DataClassification = ToBeClassified;
        }

        // NXT Customer Address
        field(60002; "NXT Customer Address"; Text[100])
        {
            Editable = false; // Customize...Edit By TP as 30-10-2024 ASB2410-0484
            DataClassification = ToBeClassified;
        }

        // NXT Customer Address 2
        field(60003; "NXT Customer Address 2"; Text[50])
        {
            Editable = false; // Customize...Edit By TP as 30-10-2024 ASB2410-0484
            DataClassification = ToBeClassified;
        }

        // NXT Customer City
        field(60004; "NXT Customer City"; Text[30])
        {
            Editable = false; // Customize...Edit By TP as 30-10-2024 ASB2410-0484
            DataClassification = ToBeClassified;
        }

        // NXT Customer Post Code
        field(60005; "NXT Customer Post Code"; Text[20])
        {
            Editable = false; // Customize...Edit By TP as 30-10-2024 ASB2410-0484
            DataClassification = ToBeClassified;
        }

        // NXT Head Office
        field(60006; "NXT Head Office"; Boolean)
        {
            DataClassification = ToBeClassified;
            // Customize...Edit By TP as 30-10-2024 ASB2410-0484
            trigger OnValidate()
            begin
                if "NXT Head Office" then begin
                    if "NXT Branch Code" = '99999' then begin //Insert 20240426 by NM for ASB2404-0561 >>>>
                        Error('%1 must not eaual to %2', Rec.FieldCaption("NXT Branch Code"), Rec."NXT Branch Code");
                    end else begin
                        "NXT Branch Code" := '';
                    end;
                end;
            end;
        }

        // NXT Branch Code
        field(60007; "NXT Branch Code"; Text[5])
        {
            DataClassification = ToBeClassified;
            Caption = 'NXT Branch Code';
            // Customize...Edit By TP as 30-10-2024 ASB2410-0484
            TableRelation = "BWK Customer & Vendor Branch"."BWK Branch Code" WHERE("BWK Source Type" = CONST(Customer), "BWK Source No." = FIELD("NXT Transfer to Customer No."));
            ValidateTableRelation = true;

            trigger OnValidate()
            var
                TempSendtoUpdate: Text[50];
            begin
                if "NXT Branch Code" <> '' then begin
                    if StrLen("NXT Branch Code") < 5 then
                        Error('Branch Code must be 5 characters');
                    "NXT Head Office" := false;

                end;
                if ("NXT Branch Code" = '00000') OR ("NXT Branch Code" = '') then begin
                    "NXT Head Office" := TRUE;
                    "NXT Branch Code" := '';
                end;
            end;
        }
    }

    var
        myInt: Integer;
}