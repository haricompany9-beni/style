# Configuration Supabase pour StylistePro

## Instructions

### 1. Créer un projet Supabase

Aller sur [supabase.com](https://supabase.com) et créer un nouveau projet.

### 2. Exécuter le schéma SQL

Dans le SQL Editor de Supabase, exécuter le script suivant :

```sql
-- ============================================
-- SCHEMA SUPABASE STYLISTEPRO
-- ============================================

-- ATELIERS
CREATE TABLE ateliers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  nom TEXT NOT NULL,
  logo_url TEXT,
  ifu TEXT,
  telephone TEXT,
  adresse TEXT,
  ville TEXT,
  pays TEXT DEFAULT 'BJ',
  mtn_number TEXT,
  orange_number TEXT,
  wave_number TEXT,
  langue TEXT DEFAULT 'fr',
  plan TEXT DEFAULT 'standard' CHECK (plan IN ('standard','pro')),
  plan_expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- CLIENTS
CREATE TABLE clients (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  atelier_id UUID REFERENCES ateliers(id) ON DELETE CASCADE,
  nom TEXT NOT NULL,
  telephone TEXT,
  email TEXT,
  adresse TEXT,
  notes TEXT,
  mesures JSONB DEFAULT '{}',
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Index pour les recherches
CREATE INDEX idx_clients_atelier ON clients(atelier_id);
CREATE INDEX idx_clients_nom ON clients(nom);

-- Trigger pour updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_clients_updated_at BEFORE UPDATE ON clients
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- COMMANDES
CREATE TABLE commandes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  atelier_id UUID REFERENCES ateliers(id) ON DELETE CASCADE,
  client_id UUID REFERENCES clients(id) ON DELETE SET NULL,
  numero TEXT UNIQUE,
  description TEXT,
  categorie TEXT,
  photos JSONB DEFAULT '[]',
  prix_total NUMERIC(10,2) DEFAULT 0,
  montant_paye NUMERIC(10,2) DEFAULT 0,
  statut TEXT DEFAULT 'en_attente' CHECK (statut IN ('en_attente','en_cours','pret','livre')),
  date_livraison DATE,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_commandes_atelier ON commandes(atelier_id);
CREATE INDEX idx_commandes_client ON commandes(client_id);
CREATE INDEX idx_commandes_statut ON commandes(statut);
CREATE INDEX idx_commandes_date_livraison ON commandes(date_livraison);

CREATE TRIGGER update_commandes_updated_at BEFORE UPDATE ON commandes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- PAIEMENTS
CREATE TABLE paiements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  commande_id UUID REFERENCES commandes(id) ON DELETE CASCADE,
  atelier_id UUID REFERENCES ateliers(id) ON DELETE CASCADE,
  montant NUMERIC(10,2) NOT NULL,
  methode TEXT DEFAULT 'cash',
  reference TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_paiements_commande ON paiements(commande_id);
CREATE INDEX idx_paiements_atelier ON paiements(atelier_id);

-- Trigger pour mettre à jour montant_paye dans commandes
CREATE OR REPLACE FUNCTION update_commande_montant_paye()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE commandes
  SET montant_paye = (
    SELECT COALESCE(SUM(montant), 0)
    FROM paiements
    WHERE commande_id = NEW.commande_id
  )
  WHERE id = NEW.commande_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_paiement_sum AFTER INSERT ON paiements
  FOR EACH ROW EXECUTE FUNCTION update_commande_montant_paye();

-- STAFF
CREATE TABLE staff (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  atelier_id UUID REFERENCES ateliers(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id),
  nom TEXT NOT NULL,
  email TEXT,
  telephone TEXT,
  role TEXT DEFAULT 'employe',
  permissions JSONB DEFAULT '{"voir_finances":false,"modifier_commandes":true,"supprimer_donnees":false,"modifier_catalogue":false}',
  actif BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_staff_atelier ON staff(atelier_id);

-- APPRENTIS
CREATE TABLE apprentis (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  atelier_id UUID REFERENCES ateliers(id) ON DELETE CASCADE,
  nom TEXT NOT NULL,
  telephone TEXT,
  tuteur_nom TEXT,
  tuteur_telephone TEXT,
  date_debut DATE,
  date_fin DATE,
  frais_total NUMERIC(10,2) DEFAULT 0,
  frais_paye NUMERIC(10,2) DEFAULT 0,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_apprentis_atelier ON apprentis(atelier_id);

-- CATALOGUE
CREATE TABLE catalogue (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  atelier_id UUID REFERENCES ateliers(id) ON DELETE CASCADE,
  titre TEXT NOT NULL,
  categorie TEXT,
  photos JSONB DEFAULT '[]',
  prix NUMERIC(10,2),
  sur_devis BOOLEAN DEFAULT false,
  description TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_catalogue_atelier ON catalogue(atelier_id);
CREATE INDEX idx_catalogue_categorie ON catalogue(categorie);

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

ALTER TABLE ateliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE commandes ENABLE ROW LEVEL SECURITY;
ALTER TABLE paiements ENABLE ROW LEVEL SECURITY;
ALTER TABLE staff ENABLE ROW LEVEL SECURITY;
ALTER TABLE apprentis ENABLE ROW LEVEL SECURITY;
ALTER TABLE catalogue ENABLE ROW LEVEL SECURITY;

-- Policies pour ATELIERS
CREATE POLICY "Users can view their own atelier" ON ateliers
  FOR SELECT USING (owner_id = auth.uid());

CREATE POLICY "Users can insert their own atelier" ON ateliers
  FOR INSERT WITH CHECK (owner_id = auth.uid());

CREATE POLICY "Users can update their own atelier" ON ateliers
  FOR UPDATE USING (owner_id = auth.uid());

-- Policies pour CLIENTS
CREATE POLICY "Users can view clients of their atelier" ON clients
  FOR SELECT USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can insert clients in their atelier" ON clients
  FOR INSERT WITH CHECK (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can update clients in their atelier" ON clients
  FOR UPDATE USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can delete clients in their atelier" ON clients
  FOR DELETE USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

-- Policies pour COMMANDES (répéter le même pattern)
CREATE POLICY "Users can view commandes of their atelier" ON commandes
  FOR SELECT USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can insert commandes in their atelier" ON commandes
  FOR INSERT WITH CHECK (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can update commandes in their atelier" ON commandes
  FOR UPDATE USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can delete commandes in their atelier" ON commandes
  FOR DELETE USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

-- Policies pour PAIEMENTS
CREATE POLICY "Users can view paiements of their atelier" ON paiements
  FOR SELECT USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can insert paiements in their atelier" ON paiements
  FOR INSERT WITH CHECK (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

-- Policies pour STAFF
CREATE POLICY "Users can view staff of their atelier" ON staff
  FOR SELECT USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can manage staff in their atelier" ON staff
  FOR ALL USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

-- Policies pour APPRENTIS
CREATE POLICY "Users can view apprentis of their atelier" ON apprentis
  FOR SELECT USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can manage apprentis in their atelier" ON apprentis
  FOR ALL USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

-- Policies pour CATALOGUE
CREATE POLICY "Users can view catalogue of their atelier" ON catalogue
  FOR SELECT USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

CREATE POLICY "Users can manage catalogue in their atelier" ON catalogue
  FOR ALL USING (
    atelier_id IN (SELECT id FROM ateliers WHERE owner_id = auth.uid())
  );

-- ============================================
-- STORAGE BUCKETS
-- ============================================

-- Créer les buckets dans l'interface Supabase Storage:
-- 1. "avatars" (public) - pour les avatars des clients
-- 2. "logos" (public) - pour les logos des ateliers
-- 3. "photos" (public) - pour les photos de commandes et catalogue
```

### 3. Configurer le fichier .env

Copier le fichier `.env.example` en `.env` et renseigner vos credentials :

```bash
SUPABASE_URL=https://votre-projet.supabase.co
SUPABASE_ANON_KEY=votre-anon-key
```

### 4. Créer les Storage Buckets

Dans l'interface Supabase Storage, créer 3 buckets publics :
- `avatars` (pour avatars clients)
- `logos` (pour logos ateliers)
- `photos` (pour photos commandes/catalogue)

### 5. Tester la connexion

Lancer l'application Flutter :

```bash
flutter pub get
flutter run
```

## Structure JSON des champs

### clients.mesures (JSONB)
```json
{
  "epaule": 40,
  "poitrine": 95,
  "taille": 75,
  "hanches": 100,
  "longueur_robe": 110,
  "longueur_pantalon": 100,
  "longueur_bras": 60,
  "tour_cuisses": 55,
  "tour_cou": 38,
  "tour_poignet": 16,
  "autres": {
    "custom_measure": 50
  }
}
```

### commandes.photos (JSONB)
```json
[
  "https://supabase.co/storage/photos/image1.jpg",
  "https://supabase.co/storage/photos/image2.jpg"
]
```

### staff.permissions (JSONB)
```json
{
  "voir_finances": false,
  "modifier_commandes": true,
  "supprimer_donnees": false,
  "modifier_catalogue": false
}
```
