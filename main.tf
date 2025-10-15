provider "azurerm" {
    features {
      
    }
}
resource "azurerm_resource_group" "web_rg" {
    name = "web-resource-group"
    location = "East Asia"
}
resource "azurerm_virtual_network" "web_vnet" { 
    name = "web-vnet"
    address_space =  ["10.0.0.0/16"]
    location = azurerm_resource_group.web_rg.location
    resource_group_name = azurerm_resource_group.web_rg.name
}
resource "azurerm_subnet" "web_subnet" { 
    name = "web-subnet"
    resource_group_name = azurerm_resource_group.web_rg.name
    virtual_network_name = azurerm_virtual_network.web_vnet.name
    address_prefixes = [ "10.0.0.0/24" ]
}
resource "azurerm_network_security_group" "web_sg" { 
    name = "web-sg"
    location = azurerm_resource_group.web_rg.location
    resource_group_name= azurerm_resource_group.web_rg.name
    security_rule {
        name = "HTTP"
        priority = 100
        direction = "Inbound"
        access = "Allow"
        protocol = "Tcp"
        source_port_range = "*" 
        destination_port_range = "80"
        source_address_prefix = "*"
        destination_address_prefix = "*"
    }
}
resource "azurerm_public_ip" "web_pip" { 
    name = "web-pip"
    location = azurerm_resource_group.web_rg.location
    resource_group_name = azurerm_resource_group.web_rg.name
    allocation_method = "Static"
}
resource "azurerm_network_interface" "web_nic" { 
    name = "web-nic"
    location = azurerm_resource_group.web_rg.location
    resource_group_name = azurerm_resource_group.web_rg.name
    ip_configuration {
      name = "web-nic"
      subnet_id = azurerm_subnet.web_subnet.id
      private_ip_address_allocation = "Dynamic"
      public_ip_address_id = azurerm_public_ip.web_pip.id
    }
}
resource "azurerm_network_interface_security_group_association" "web_nic_nsg" {
    network_interface_id = azurerm_network_interface.web_nic.id
    network_security_group_id = azurerm_network_security_group.web_sg.id
}

 resource "azurerm_linux_virtual_machine" "web_vm" { 
    name = "web-vm"
    resource_group_name = azurerm_resource_group.web_rg.name
    location= azurerm_resource_group.web_rg.location
    size= "Standard_B2s_v2"
    admin_username ="azureuser"
    network_interface_ids = [azurerm_network_interface.web_nic.id]
    admin_ssh_key { 
        username = "azureuser"
        public_key = file ("~/.ssh/id_rsa.pub")
    }
    os_disk { 
        caching = "ReadWrite"
        storage_account_type = "Standard_LRS"
    }
    source_image_reference {
        publisher = "Canonical"
        offer = "UbuntuServer"
        sku = "18.04-LTS"
        version = "latest"
    }
    custom_data = base64encode(<<-EOF
    #! /bin/bash
    apt-get update
    apt-get install -y apache2
    systemctl start apache2
    systemctl enable apache2
    echo "<h1> Hello from Terraform on Azure </h1>" > /var/www/html/index.html
    EOF
    )
 }