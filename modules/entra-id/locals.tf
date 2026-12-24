locals {
  common_tags = merge(
    {
      environment = var.environment
      workload    = var.workload
      managed_by  = "terraform"
    },
    var.tags
  )

  security_groups = {
    platform_admins = {
      description = "Azure Landing Zone platform administrators"
    }
    connectivity_admins = {
      description = "Azure Landing Zone connectivity administrators"
    }
    security_admins = {
      description = "Azure Landing Zone security administrators"
    }
    identity_admins = {
      description = "Azure Landing Zone identity administrators"
    }
  }

  directory_role_names = setunion(
    var.privileged_role_names,
    toset(flatten([for roles in values(var.directory_role_assignments) : roles])),
    toset([for administrative_unit in values(var.administrative_units) : administrative_unit.role_name]),
    toset([for member in values(var.entra_pim_eligible_members) : member.role_name])
  )

  administrative_unit_role_members = {
    for assignment in flatten([
      for administrative_unit_key, administrative_unit in var.administrative_units : [
        {
          key                     = administrative_unit_key
          administrative_unit_key = administrative_unit_key
          role_name               = administrative_unit.role_name
          principal_id            = administrative_unit.principal_id
        }
      ]
      ]) : assignment.key => {
      administrative_unit_key = assignment.administrative_unit_key
      role_name               = assignment.role_name
      principal_id            = assignment.principal_id
    }
  }

  directory_role_assignments = {
    for assignment in flatten([
      for group_key, role_names in var.directory_role_assignments : [
        for role_name in role_names : {
          key       = "${group_key}/${role_name}"
          group_key = group_key
          role_name = role_name
        }
      ]
      ]) : assignment.key => {
      group_key = assignment.group_key
      role_name = assignment.role_name
    }
  }

  federated_identity_credentials = {
    for cred in flatten([
      for application_key, application in var.applications : [
        for credential_key, credential in application.federated_identity_credentials : {
          key             = "${application_key}/${credential_key}"
          application_key = application_key
          display_name    = credential.display_name
          description     = credential.description
          audiences       = credential.audiences
          issuer          = credential.issuer
          subject         = credential.subject
        }
      ]
      ]) : cred.key => {
      application_key = cred.application_key
      display_name    = cred.display_name
      description     = cred.description
      audiences       = cred.audiences
      issuer          = cred.issuer
      subject         = cred.subject
    }
  }

  b2b_catalog_groups = toset(flatten([
    for pkg in var.b2b_access_packages : pkg.group_keys
  ]))

  b2b_package_group_links = {
    for item in flatten([
      for pkg_key, pkg in var.b2b_access_packages : [
        for grp_key in pkg.group_keys : {
          key         = "${pkg_key}/${grp_key}"
          pkg_key     = pkg_key
          grp_key     = grp_key
          access_type = pkg.access_type
        }
      ]
      ]) : item.key => {
      pkg_key     = item.pkg_key
      grp_key     = item.grp_key
      access_type = item.access_type
    }
  }
}
