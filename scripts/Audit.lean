module

public meta import Lean.Elab.Command
import all LiteralCase
import all LiteralCase.Defs
import all LiteralCase.Equivalence
import all LiteralCase.Dispatch
import all Palomar.Solution

/-! Recursively inspect dependencies of every proof and definition. -/

open Lean Elab Command

namespace Audit

meta def allowed : List Name := [``propext, ``Quot.sound, ``Classical.choice]

elab "#audit" : command => do
  let env ← getEnv
  let mut found := false
  for mod in env.header.moduleNames, data in env.header.moduleData do
    if (`LiteralCase).isPrefixOf mod || mod == `Palomar.Solution then
      for name in data.constNames do
        let dependencies ← liftCoreM <| collectAxioms name
        for dep in dependencies do
          unless allowed.contains dep do
            throwError m!"{name} uses {dep}"
        if mod == `Palomar.Solution && (env.find? name).any (·.isTheorem) &&
            (`LiteralCaseChallenge).isPrefixOf name then
          found := true
          logInfo m!"{name} uses {dependencies}"
  unless found do throwError "No comparison theorem found"

end Audit

#audit
