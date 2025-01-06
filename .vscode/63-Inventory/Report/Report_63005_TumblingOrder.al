
report 63005 "NXT Tumbling Order Report"
{
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63005_TumblingOrderReport.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem("Assembly Header"; "Assembly Header")
        {
            DataItemTableView = where("NXT Production Type" = filter(Tumbling));
            column(No_; "No.") { }
            column(Description; Description) { }
            //Packing Cost
            column(NXT_Tumb__Cost_Finished_B_kg_; "NXT Tumb. Cost Finished(B/kg)") { }
            column(NXT_Tumb__Total_Packing_B_kg_; "NXT Tumb. Total Packing(B/kg)") { }
            column(NXT_Tumb__Total_Cost_B_kg_; "NXT Tumb. Total Cost(B/kg)") { }
            //Packing Cost
            //Product Pack
            column(NXT_Tumb__Cost_per_Pack; "NXT Tumb. Cost per Pack") { }
            column(NXT_Tumb__Packing_Yield___; "NXT Tumb. Packing Yield(%)") { }
            column(NXT_Tumb__Cost_After_Yield_per_Pack; "NXT Tumb. Cost After Yield per Pack") { }
            //Product Pack
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(CheckProduct; CheckProduct) { }

            dataitem("Assembly Line Item"; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = where(Type = filter(Item));
                column(Material; Description) { }
                column(Type; Type) { }
                column(MaterialNo_; "No.") { }
                column(Unit_Cost; "Unit Cost") { }
                column(Cost_Amount; "NXT Material Cost") { }
                column(NXT_Material_Weight_kg_; "NXT Material Weight(Kg)") { }
                column(NXT_Tumb__Triming_Wt_; "NXT Tumb. Triming Wt.") { }
                column(NXT_Tumb__Triming_Yield___; "NXT Tumb. Triming Yield(%)") { }
                column(NXT_Tumb__Tumbling_Wt_; "NXT Tumb. Tumbling Wt.") { }
                column(NXT_Tumb__Tumbling_Yield___; "NXT Tumb. Tumbling Yield(%)") { }
                column(NXT_Tumb__Cutting_Wt_; "NXT Tumb. Cutting Wt.") { }
                column(NXT_Tumb__Cutting_Yield___; "NXT Tumb. Cutting Yield(%)") { }
            }
            dataitem("Assembly Line Resource"; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = where(Type = filter(Resource));
                column(ResourceMaterial; Description) { }
                column(ResourceType; Type) { }
                column(ResourceMaterialNo_; "No.") { }
                column(ResourceUnit_Cost; "Unit Cost") { }
                column(ResourceCost_Amount; "Cost Amount") { }
                column(ResourceNXT_Material_Weight_kg_; "NXT Material Weight(Kg)") { }

                trigger OnAfterGetRecord()
                var
                    myInt: Integer;
                begin

                end;
            }
            trigger OnAfterGetRecord()
            var
                AssemblyOrderline: Record "Assembly Line";
            begin
                AssemblyOrderline.Reset();
                AssemblyOrderline.SetFilter("Document Type", '%1', "Assembly Header"."Document Type");
                AssemblyOrderline.SetFilter("Document No.", '%1', "Assembly Header"."No.");
                AssemblyOrderline.SetFilter(Type, '%1', AssemblyOrderline.Type::Resource);
                if AssemblyOrderline.FindFirst() then
                    CheckProduct := true;
            end;
        }

    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);
        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        CheckProduct: Boolean;

}
//Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297